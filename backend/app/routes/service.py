"""Rotas: criar, listar, ver, editar, duplicar, excluir e pedir otimização (doc §13, §14)."""

import uuid

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core import plans
from app.core.errors import InvalidState, NoGeocodedStops, RouteBusy, ValidationError
from app.geocoding.service import GeocodeUsage
from app.infra import queue
from app.models import Job, Route, RouteLeg, Stop, User, point_wkt
from app.schemas import (
    LegOut,
    LonLat,
    OptimizeIn,
    RouteCreate,
    RouteOut,
    RoutePatch,
    RouteSummaryOut,
    UnassignedOut,
)
from app.services import Services
from app.stops.service import local_time, route_context, stop_out


async def create_route(
    session: AsyncSession, svc: Services, user: User, body: RouteCreate
) -> Route:
    route = Route(
        id=uuid.uuid4(),
        user_id=user.id,
        name=body.name,
        country=user.country or svc.settings.default_country,
        timezone=svc.settings.default_timezone,
        departure_at=body.departure_at,
        end_mode=body.end_mode,
    )
    await _apply_places(svc, route, body.start, body.start_address, body.end, body.end_address)
    session.add(route)
    await session.flush()
    await session.refresh(route)
    return route


async def patch_route(
    session: AsyncSession, svc: Services, route: Route, body: RoutePatch
) -> Route:
    if route.status in ("optimizing", "in_progress"):
        raise InvalidState(f"route is {route.status}", status=route.status)
    fields = body.model_fields_set
    if body.name is not None:
        route.name = body.name
    reorder_needed = False
    if "departure_at" in fields:
        route.departure_at = body.departure_at
        reorder_needed = True
    if body.end_mode is not None:
        route.end_mode = body.end_mode
        reorder_needed = True
    if fields & {"start", "start_address", "end", "end_address"}:
        await _apply_places(svc, route, body.start, body.start_address, body.end, body.end_address)
        reorder_needed = True
    if route.end_mode == "address" and route.end_location is None:
        raise ValidationError("end_mode=address needs end or end_address", field="end")
    if reorder_needed and route.status == "optimized":
        route.status = "draft"
    await session.flush()
    await session.refresh(route)
    return route


async def _apply_places(
    svc: Services,
    route: Route,
    start: LonLat | None,
    start_address: str | None,
    end: LonLat | None,
    end_address: str | None,
) -> None:
    """Partida e chegada: coordenada (localização do aparelho) ou endereço (geocodificado)."""
    if start or start_address:
        point = start or await _geocode_place(svc, route, start_address or "", "start")
        route.start_location = point_wkt(point.lon, point.lat)
        route.start_address = start_address
        # start_lon/start_lat são lidos do banco; atualiza já para o contexto da geocodificação
        route.start_lon, route.start_lat = point.lon, point.lat  # type: ignore[misc]
    if end or end_address:
        point = end or await _geocode_place(svc, route, end_address or "", "end")
        route.end_location = point_wkt(point.lon, point.lat)
        route.end_address = end_address
        route.end_lon, route.end_lat = point.lon, point.lat  # type: ignore[misc]


async def _geocode_place(svc: Services, route: Route, address: str, field: str) -> LonLat:
    ctx = await route_context(svc, route)
    result = await svc.geocoding.geocode_address(address, GeocodeUsage(), ctx)
    if result is None:
        raise ValidationError(f"{field} address not found", field=field)
    return LonLat(lon=result.lon, lat=result.lat)


async def list_routes(session: AsyncSession, user: User) -> list[RouteSummaryOut]:
    counts = select(Stop.route_id, func.count().label("n")).group_by(Stop.route_id).subquery()
    rows = await session.execute(
        select(Route, func.coalesce(counts.c.n, 0))
        .outerjoin(counts, counts.c.route_id == Route.id)
        .where(Route.user_id == user.id)
        .order_by(Route.created_at.desc())
    )
    return [
        RouteSummaryOut(
            id=r.id,
            name=r.name,
            status=r.status,
            departure_at=r.departure_at,
            stop_count=n,
            total_distance_m=r.total_distance_m,
            created_at=r.created_at,
        )
        for r, n in rows
    ]


async def route_out(session: AsyncSession, route: Route) -> RouteOut:
    stops = (
        (
            await session.execute(
                select(Stop)
                .where(Stop.route_id == route.id)
                .order_by(Stop.sequence.asc().nulls_last(), Stop.created_at)
            )
        )
        .scalars()
        .all()
    )
    legs = (
        (
            await session.execute(
                select(RouteLeg).where(RouteLeg.route_id == route.id).order_by(RouteLeg.idx)
            )
        )
        .scalars()
        .all()
    )
    return RouteOut(
        id=route.id,
        name=route.name,
        status=route.status,
        country=route.country,
        timezone=route.timezone,
        departure_at=local_time(route.departure_at, route.timezone),
        start=LonLat(lon=route.start_lon, lat=route.start_lat)
        if route.start_lon is not None
        else None,
        start_address=route.start_address,
        end_mode=route.end_mode,
        end=LonLat(lon=route.end_lon, lat=route.end_lat) if route.end_lon is not None else None,
        end_address=route.end_address,
        current_leg=route.current_leg,
        total_distance_m=route.total_distance_m,
        total_duration_s=route.total_duration_s,
        original_distance_m=route.original_distance_m,
        started_at=local_time(route.started_at, route.timezone),
        finished_at=local_time(route.finished_at, route.timezone),
        stops=[stop_out(s, route.timezone) for s in stops],
        legs=[
            LegOut(
                idx=leg.idx,
                from_stop_id=leg.from_stop_id,
                to_stop_id=leg.to_stop_id,
                polyline6=leg.polyline6,
                distance_m=leg.distance_m,
                duration_s=leg.duration_s,
            )  # fmt: skip
            for leg in legs
        ],
        unassigned=[
            UnassignedOut(stop_id=s.id, reason=s.unassigned_reason)
            for s in stops
            if s.unassigned_reason
        ],
    )


async def duplicate_route(session: AsyncSession, user: User, route: Route) -> Route:
    """RF-10: copia partida, chegada e paradas; a cópia começa como rascunho."""
    copy = Route(
        id=uuid.uuid4(),
        user_id=user.id,
        name=f"{route.name} (cópia)",
        country=route.country,
        timezone=route.timezone,
        start_location=point_wkt(route.start_lon, route.start_lat)
        if route.start_lon is not None
        else None,
        start_address=route.start_address,
        end_mode=route.end_mode,
        end_location=point_wkt(route.end_lon, route.end_lat) if route.end_lon is not None else None,
        end_address=route.end_address,
    )
    stops = (
        (
            await session.execute(
                select(Stop).where(Stop.route_id == route.id).order_by(Stop.created_at)
            )
        )
        .scalars()
        .all()
    )
    plans.ensure_stops(await plans.plan_for(session, user), len(stops))
    session.add(copy)
    await session.flush()
    for s in stops:
        session.add(
            Stop(
                route_id=copy.id,
                raw_address=s.raw_address,
                address_key=s.address_key,
                complements=list(s.complements or []),
                package_count=s.package_count,
                location=point_wkt(s.lon, s.lat) if s.lon is not None else None,
                geocode_source=s.geocode_source,
                geocode_confidence=s.geocode_confidence,
                geocode_label=s.geocode_label,
                district=s.district,
                needs_review=s.needs_review,
                time_window_start=s.time_window_start,
                time_window_end=s.time_window_end,
                service_time_s=s.service_time_s,
                priority=s.priority,
                notes=s.notes,
            )  # fmt: skip
        )
    await session.flush()
    await session.refresh(copy)
    return copy


async def request_optimize(
    session: AsyncSession, user: User, route: Route, body: OptimizeIn
) -> Job:
    """Valida, muda a rota para 'optimizing', grava o job e devolve (a API responde 202)."""
    if route.status == "optimizing":
        running = await session.execute(
            select(Job.id)
            .where(
                Job.kind == "optimize_route",
                Job.status.in_(("queued", "running")),
                Job.payload["route_id"].astext == str(route.id),
            )  # fmt: skip
            .order_by(Job.id.desc())
        )
        raise RouteBusy("route is already optimizing", job_id=running.scalars().first())
    if route.status not in ("draft", "optimized", "in_progress"):
        raise InvalidState(f"route is {route.status}", status=route.status)
    if body.mode == "remaining" and body.from_ is None:
        raise ValidationError("mode=remaining needs from", field="from")
    if body.mode == "full" and route.start_location is None:
        raise InvalidState("route has no start", missing="start")
    has_stops = await session.execute(
        select(func.count()).where(
            Stop.route_id == route.id, Stop.status == "pending", Stop.location.isnot(None)
        )
    )
    pending = has_stops.scalar_one()
    if not pending:
        raise NoGeocodedStops("no pending stops with coordinates")

    # Limites do plano (RF-17, RF-35): rota grande de quando era Pro, e otimizações do dia
    plan = await plans.plan_for(session, user)
    plans.ensure_stops(plan, pending)
    day = plans.usage_day(route.timezone)
    await plans.take_optimization(session, user.id, plan, day)

    payload: dict = {"route_id": str(route.id), "mode": body.mode, "usage_day": day.isoformat()}
    if body.from_:
        payload["from"] = {"lon": body.from_.lon, "lat": body.from_.lat}
    route.status = "optimizing"
    job = await queue.enqueue(session, "optimize_route", payload, user.id)
    return job
