"""Job optimize_route e reordenação manual (doc §13).

optimize_route:
 1. carrega rota e paradas pendentes com coordenada;
 2. matriz no Valhalla; problema no VROOM (janelas, tempo de serviço, prioridade, chegada);
 3. grava sequence, eta e unassigned_reason nas paradas, trechos em route_legs e totais;
 4. original_distance_m (ordem em que foram adicionadas) só na primeira otimização.
reorder (RF-34): grava a ordem escolhida e recalcula trechos e horários, sem VROOM.
"""

import uuid
from dataclasses import dataclass
from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy import delete, func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import InvalidState, NoGeocodedStops, NotFound, ValidationError
from app.infra import queue
from app.models import Route, RouteLeg, Stop
from app.optimization.valhalla import UNREACHABLE, Matrix, Point
from app.optimization.vroom import VroomJob
from app.services import Services

PENDING = "pending"


@dataclass
class Plan:
    """Pontos da otimização: índice 0 = partida; 1..n = paradas; opcional: chegada."""

    points: list[Point]
    stops: list[Stop]
    end_index: int | None


def _tz(route: Route) -> ZoneInfo:
    return ZoneInfo(route.timezone or "America/Sao_Paulo")


def _now(route: Route) -> datetime:
    return datetime.now(_tz(route)).replace(second=0, microsecond=0)


def _departure(route: Route) -> datetime:
    tz = _tz(route)
    dep = route.departure_at or datetime.now(tz).replace(second=0, microsecond=0)
    return dep.astimezone(tz)


def service_time(stop: Stop, extra_per_package: int) -> int:
    return stop.service_time_s + extra_per_package * max(0, stop.package_count - 1)


def time_window(stop: Stop, departure: datetime) -> tuple[int, int] | None:
    """Janela do dia da saída, em segundos desde a saída (no fuso da rota)."""
    if not stop.time_window_start and not stop.time_window_end:
        return None
    day = departure.date()
    tz = departure.tzinfo

    def secs(t, default: int) -> int:  # type: ignore[no-untyped-def]
        if t is None:
            return default
        moment = datetime.combine(day, t, tzinfo=tz)
        return int((moment - departure).total_seconds())

    start = max(0, secs(stop.time_window_start, 0))
    end = secs(stop.time_window_end, 24 * 3600 * 2)
    return (start, max(start, end))


async def build_plan(
    session: AsyncSession, route: Route, mode: str, from_point: Point | None
) -> Plan:
    stops = (
        (
            await session.execute(
                select(Stop)
                .where(Stop.route_id == route.id, Stop.status == PENDING, Stop.location.isnot(None))
                .order_by(Stop.created_at)
            )
        )
        .scalars()
        .all()
    )
    if not stops:
        raise NoGeocodedStops("no pending stops with coordinates")
    if mode == "remaining" and from_point:
        start = from_point
    elif route.start_lon is not None:
        start = (route.start_lon, route.start_lat)
    else:
        raise InvalidState("route has no start", missing="start")
    points: list[Point] = [start] + [(s.lon, s.lat) for s in stops]
    end_index = None
    if route.end_mode == "return":
        end_index = 0
    elif route.end_mode == "address" and route.end_lon is not None:
        points.append((route.end_lon, route.end_lat))
        end_index = len(points) - 1
    return Plan(points=points, stops=list(stops), end_index=end_index)


async def run_optimize(session: AsyncSession, svc: Services, job_id: int, payload: dict) -> dict:
    route = await session.get(Route, uuid.UUID(payload["route_id"]), with_for_update=True)
    if route is None:
        raise NotFound("route gone")
    plan = await build_plan(
        session, route, payload.get("mode", "full"), _point(payload.get("from"))
    )
    running = route.started_at is not None and route.finished_at is None
    # Rota em andamento: o restante sai de agora, não do horário de saída original
    departure = _now(route) if running else _departure(route)
    extra = svc.settings.extra_package_service_s

    matrix = await svc.valhalla.matrix(plan.points)
    vjobs = [
        VroomJob(
            location_index=i,
            service_s=service_time(s, extra),
            priority=s.priority,
            time_window=time_window(s, departure),
        )
        for i, s in enumerate(plan.stops, start=1)
    ]
    solution = await svc.vroom.solve_jobs(matrix, vjobs, plan.end_index)

    if await queue.is_canceled(session, job_id):
        route.status = route.resting_status
        return {"route_id": str(route.id), "canceled": True}

    ordered = [plan.stops[step.location_index - 1] for step in solution.jobs]
    unassigned = [plan.stops[i - 1] for i in solution.unassigned]
    for s in plan.stops:
        s.sequence, s.eta, s.unassigned_reason = None, None, None
    # Em andamento: a numeração continua depois das paradas já feitas
    first = 1
    if running:
        done_max = await session.execute(
            select(func.max(Stop.sequence)).where(Stop.route_id == route.id, Stop.status != PENDING)
        )
        first = (done_max.scalar_one() or 0) + 1
    for seq, (stop, step) in enumerate(zip(ordered, solution.jobs, strict=True), start=first):
        stop.sequence = seq
        stop.eta = departure + timedelta(seconds=step.arrival_s)
    for s in unassigned:
        s.unassigned_reason = (
            "time_window" if (s.time_window_start or s.time_window_end) else "unreachable"
        )

    end_point = plan.points[plan.end_index] if plan.end_index is not None else None
    await write_legs(session, svc, route, plan.points[0], ordered, end_point)

    if solution.end_arrival_s is not None:
        route.total_duration_s = solution.end_arrival_s
    elif solution.jobs:
        route.total_duration_s = solution.jobs[-1].arrival_s + service_time(ordered[-1], extra)
    if route.original_distance_m is None:
        route.original_distance_m = _original_distance(matrix, len(plan.stops), plan.end_index)
    if running:
        route.status = "in_progress"
    else:
        route.departure_at = departure
        route.status = "optimized"
    route.current_leg = 0
    return {"route_id": str(route.id), "unassigned": len(unassigned)}


async def write_legs(
    session: AsyncSession,
    svc: Services,
    route: Route,
    start: Point,
    ordered: list[Stop],
    end: Point | None,
) -> list[RouteLeg]:
    """Trechos partida → paradas → chegada. Pontos repetidos viram trecho de 0 m."""
    nodes: list[tuple[uuid.UUID | None, Point]] = [(None, start)] + [
        (s.id, (s.lon, s.lat)) for s in ordered
    ]
    if end is not None:
        nodes.append((None, end))

    unique: list[Point] = []
    for _, p in nodes:
        if not unique or unique[-1] != p:
            unique.append(p)
    geometry = await svc.valhalla.route(unique) if len(unique) > 1 else None
    geom_legs = geometry.legs if geometry else []
    leg_details = geometry.leg_stats if geometry else []

    await session.execute(delete(RouteLeg).where(RouteLeg.route_id == route.id))
    legs, gi = [], 0
    for idx, ((a_id, a), (b_id, b)) in enumerate(zip(nodes, nodes[1:])):  # noqa: B905
        if a == b:
            shape, dist, dur = "", 0, 0
        else:
            shape = geom_legs[gi]
            dist, dur = leg_details[gi]
            gi += 1
        legs.append(
            RouteLeg(
                route_id=route.id,
                idx=idx,
                from_stop_id=a_id,
                to_stop_id=b_id,
                polyline6=shape,
                distance_m=dist,
                duration_s=dur,
            )  # fmt: skip
        )
    session.add_all(legs)
    route.total_distance_m = sum(leg.distance_m for leg in legs)
    return legs


async def reorder(
    session: AsyncSession, svc: Services, route: Route, stop_ids: list[uuid.UUID]
) -> None:
    """RF-34: ordem manual. Recalcula trechos e horários com o Valhalla, sem VROOM."""
    if route.status not in ("draft", "optimized"):
        raise InvalidState(f"route is {route.status}", status=route.status)
    stops = {
        s.id: s
        for s in (
            await session.execute(
                select(Stop).where(Stop.route_id == route.id, Stop.status == PENDING)
            )
        ).scalars()
    }
    if set(stop_ids) != {i for i, s in stops.items() if s.lon is not None}:
        raise ValidationError("stop_ids must list every pending stop with coordinates once")
    if route.start_lon is None:
        raise InvalidState("route has no start", missing="start")
    ordered = [stops[i] for i in stop_ids]
    end = None
    if route.end_mode == "return":
        end = (route.start_lon, route.start_lat)
    elif route.end_mode == "address" and route.end_lon is not None:
        end = (route.end_lon, route.end_lat)
    legs = await write_legs(session, svc, route, (route.start_lon, route.start_lat), ordered, end)

    departure = _departure(route)
    extra = svc.settings.extra_package_service_s
    t = 0
    for seq, (stop, leg) in enumerate(zip(ordered, legs, strict=False), start=1):
        t += leg.duration_s
        stop.sequence, stop.eta, stop.unassigned_reason = (
            seq,
            departure + timedelta(seconds=t),
            None,
        )
        t += service_time(stop, extra)
    if end is not None and len(legs) > len(ordered):
        t += legs[-1].duration_s
    route.total_duration_s = t
    route.departure_at = departure
    route.status = "optimized"


def _original_distance(matrix: Matrix, n_stops: int, end_index: int | None) -> int:
    """Distância visitando as paradas na ordem em que foram adicionadas (doc §13, passo 7)."""
    order = list(range(n_stops + 1)) + ([end_index] if end_index is not None else [])
    total = sum(matrix.distances[a][b] for a, b in zip(order, order[1:], strict=False))
    return min(total, UNREACHABLE)


def _point(p: dict | None) -> Point | None:
    return (p["lon"], p["lat"]) if p else None
