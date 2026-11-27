"""Paradas: adicionar (colar lista), agrupar, editar, mover pino, separar, excluir.

Regras do doc:
- RF-18: entradas com o mesmo endereço (mesma chave, ignorando complemento) viram uma parada,
  somando pacotes e reunindo complementos e observações. Desfazer separa em uma por pacote.
- RF-17 / §14: no máximo 250 paradas por rota depois do agrupamento (route_too_large).
- RF-21: confiança < 0,7 ou sem coordenada → needs_review.
- RF-15/22: pino movido vira referência permanente para o endereço.
- Mudou a lista ou um pino de rota otimizada: a rota volta para "draft" (ordem antiga não vale).
"""

import uuid
from dataclasses import dataclass
from datetime import datetime
from zoneinfo import ZoneInfo

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import get_settings
from app.core import plans
from app.core.errors import InvalidState, NotFound, ValidationError
from app.geocoding.normalize import cache_key, normalize
from app.geocoding.service import GeocodedStop, GeocodeUsage, GeoContext
from app.geocoding.types import GeocodeResult
from app.models import Route, Stop, User, point_wkt
from app.schemas import AddSummary, LonLat, NewStop, StopOut, StopPatch
from app.services import Services

EDITABLE_STATUSES = ("draft", "optimized")


@dataclass
class AddResult:
    stops: list[Stop]
    summary: AddSummary
    usage: GeocodeUsage


def local_time(dt: datetime | None, tz: str | None) -> datetime | None:
    """Horários saem no fuso da rota (doc §14: "datas em ISO 8601 com fuso"; §19: fuso da rota)."""
    if dt is None:
        return None
    return dt.astimezone(ZoneInfo(tz or get_settings().default_timezone))


def stop_out(s: Stop, tz: str | None = None) -> StopOut:
    return StopOut(
        id=s.id,
        raw_address=s.raw_address,
        complements=list(s.complements or []),
        package_count=s.package_count,
        location=LonLat(lon=s.lon, lat=s.lat) if s.lon is not None else None,
        geocode_source=s.geocode_source,
        geocode_confidence=s.geocode_confidence,
        label=s.geocode_label,
        district=s.district,
        needs_review=s.needs_review,
        time_window_start=s.time_window_start,
        time_window_end=s.time_window_end,
        service_time_s=s.service_time_s,
        priority=s.priority,
        sequence=s.sequence,
        eta=local_time(s.eta, tz),
        status=s.status,
        failure_reason=s.failure_reason,
        has_photo=s.proof_photo_key is not None,
        proof_note=s.proof_note,
        notes=s.notes,
        completed_at=local_time(s.completed_at, tz),
    )


async def route_context(svc: Services, route: Route) -> GeoContext:
    """Cidade e centro da rota: pela partida, se houver; senão o padrão da configuração."""
    cfg = svc.settings
    if route.start_lon is not None and svc.geocoding.local:
        city = await svc.geocoding.local.nearest_city(route.start_lon, route.start_lat)
        hint = f"{city.name}, {city.uf}" if city else cfg.city_hint
        return GeoContext(hint, route.start_lon, route.start_lat, route.country or "BR")
    return GeoContext(cfg.city_hint, cfg.city_center_lon, cfg.city_center_lat, "BR")


async def owned_route(session: AsyncSession, user: User, route_id: uuid.UUID) -> Route:
    route = await session.get(Route, route_id)
    if route is None or route.user_id != user.id:
        raise NotFound("route not found")
    return route


async def owned_stop(session: AsyncSession, user: User, stop_id: uuid.UUID) -> tuple[Stop, Route]:
    stop = await session.get(Stop, stop_id)
    if stop is None:
        raise NotFound("stop not found")
    route = await owned_route(session, user, stop.route_id)
    return stop, route


def ensure_editable(route: Route) -> None:
    if route.status not in EDITABLE_STATUSES:
        raise InvalidState(f"route is {route.status}", status=route.status)


def invalidate_order(route: Route) -> None:
    if route.status == "optimized":
        route.status = "draft"


async def add_stops(
    session: AsyncSession,
    svc: Services,
    route: Route,
    entries: list[NewStop],
    service_s: int | None = None,
) -> AddResult:
    """service_s: tempo em cada parada das paradas novas (preferência do usuário, RF-02)."""
    ensure_editable(route)
    ctx = await route_context(svc, route)
    # Limite do plano ANTES de localizar: nenhuma consulta paga para paradas que não vão caber
    await check_stop_limit(session, route, [e.raw_address for e in entries], ctx)
    usage = GeocodeUsage()
    # Escolhidas no autocompletar já vêm localizadas; as outras passam pela cadeia (doc §12).
    typed = [e.raw_address for e in entries if e.pick is None]
    found = iter(await svc.geocoding.geocode_many(typed, usage, ctx) if typed else [])
    geocoded = [_picked(e, ctx) if e.pick else next(found) for e in entries]

    existing = (
        (await session.execute(select(Stop).where(Stop.route_id == route.id))).scalars().all()
    )
    by_key: dict[str, Stop] = {s.address_key: s for s in existing if s.address_key}
    touched: dict[uuid.UUID | int, Stop] = {}
    new_count, grouped = 0, 0
    default_service = service_s if service_s is not None else svc.settings.default_service_s

    for entry, g in zip(entries, geocoded, strict=True):
        stop = by_key.get(g.address_key)
        if stop is not None:
            _merge(stop, g, entry.notes)
            grouped += 1
        else:
            stop = _new_stop(route.id, g, entry.notes, default_service)
            session.add(stop)
            by_key[g.address_key] = stop
            new_count += 1
        touched[id(stop)] = stop

    invalidate_order(route)
    await session.flush()
    stops = list(touched.values())
    for s in stops:
        await session.refresh(s)
    return AddResult(
        stops=stops,
        summary=AddSummary(entries=len(entries), stops=len(stops), grouped=grouped),
        usage=usage,
    )


async def check_stop_limit(
    session: AsyncSession, route: Route, raw_addresses: list[str], ctx: GeoContext
) -> None:
    """Quantas paradas a rota teria depois de agrupar (a chave sai do texto, sem consulta)."""
    keys = (
        (await session.execute(select(Stop.address_key).where(Stop.route_id == route.id)))
        .scalars()
        .all()
    )
    known = {k for k in keys if k}
    new = {cache_key(normalize(raw, ctx.city_hint).query) for raw in raw_addresses} - known
    plans.ensure_stops(await plans.plan_of_owner(session, route.user_id), len(keys) + len(new))


def _picked(entry: NewStop, ctx: GeoContext) -> GeocodedStop:
    """Parada vinda de uma sugestão escolhida pelo motorista: não precisa de conferência."""
    pick = entry.pick
    assert pick is not None
    norm = normalize(entry.raw_address, ctx.city_hint)
    approx = pick.number_status == "approx"
    return GeocodedStop(
        input_index=0,
        raw_address=entry.raw_address,
        query=norm.query,
        address_key=cache_key(norm.query),
        complement=norm.complement,
        result=GeocodeResult(
            lon=pick.lon,
            lat=pick.lat,
            label=pick.label,
            district=pick.district,
            confidence=0.75 if approx else 0.95,
            source=pick.source,
            result_type="interpolated" if approx else "houseNumber",
        ),
        review_reasons=(),
    )


def _new_stop(route_id: uuid.UUID, g: GeocodedStop, notes: str | None, service_s: int) -> Stop:
    r = g.result
    return Stop(
        route_id=route_id,
        raw_address=g.raw_address,
        address_key=g.address_key,
        complements=[g.complement] if g.complement else [],
        package_count=1,
        location=point_wkt(r.lon, r.lat) if r else None,
        geocode_source=r.source.removeprefix("cache:") if r else None,
        geocode_confidence=r.confidence if r else None,
        geocode_label=r.label or None if r else None,
        district=r.district if r else None,
        needs_review=g.needs_review,
        service_time_s=service_s,
        notes=notes,
    )


def _merge(stop: Stop, g: GeocodedStop, notes: str | None) -> None:
    stop.package_count += 1
    if g.complement and g.complement not in (stop.complements or []):
        stop.complements = [*(stop.complements or []), g.complement]
    if notes:
        stop.notes = f"{stop.notes}\n{notes}" if stop.notes else notes


async def patch_stop(
    session: AsyncSession, svc: Services, stop: Stop, route: Route, body: StopPatch
) -> Stop:
    ensure_editable(route)
    ctx = await route_context(svc, route)
    fields = body.model_fields_set
    changes_order = False

    if body.raw_address is not None and body.raw_address != stop.raw_address:
        g = (await svc.geocoding.geocode_many([body.raw_address], GeocodeUsage(), ctx))[0]
        r = g.result
        stop.raw_address = body.raw_address
        stop.address_key = g.address_key
        stop.location = point_wkt(r.lon, r.lat) if r else None
        stop.geocode_source = r.source.removeprefix("cache:") if r else None
        stop.geocode_confidence = r.confidence if r else None
        stop.geocode_label = (r.label or None) if r else None
        stop.district = r.district if r else None
        stop.needs_review = g.needs_review
        changes_order = True

    if body.location is not None:
        stop.location = point_wkt(body.location.lon, body.location.lat)
        stop.needs_review = False
        changes_order = True
        if body.pin_moved:
            stop.geocode_source = "user_pin"
            stop.geocode_confidence = 1.0
            await svc.geocoding.remember_pin(
                ctx, stop.raw_address, body.location.lon, body.location.lat
            )

    for name in ("complements", "notes", "service_time_s", "priority", "package_count"):
        if name in fields and getattr(body, name) is not None:
            setattr(stop, name, getattr(body, name))
    if "time_window_start" in fields or "time_window_end" in fields:
        start = body.time_window_start if "time_window_start" in fields else stop.time_window_start
        end = body.time_window_end if "time_window_end" in fields else stop.time_window_end
        if start and end and end <= start:
            raise ValidationError("time window end must be after start", field="time_window_end")
        stop.time_window_start, stop.time_window_end = start, end
        changes_order = True

    if changes_order or fields & {"service_time_s", "priority", "package_count"}:
        invalidate_order(route)
    await session.flush()
    await session.refresh(stop)
    return stop


async def delete_stop(session: AsyncSession, stop: Stop, route: Route) -> None:
    ensure_editable(route)
    await session.delete(stop)
    invalidate_order(route)
    await session.flush()


async def ungroup_stop(session: AsyncSession, stop: Stop, route: Route) -> list[Stop]:
    """Separa uma parada agrupada em uma por pacote, todas na mesma coordenada (RF-18)."""
    ensure_editable(route)
    if stop.package_count <= 1:
        return [stop]
    total = (
        await session.execute(select(func.count()).where(Stop.route_id == route.id))
    ).scalar_one()
    plans.ensure_stops(
        await plans.plan_of_owner(session, route.user_id), total + stop.package_count - 1
    )
    complements = list(stop.complements or [])
    created = []
    for i in range(1, stop.package_count):
        created.append(
            Stop(
                route_id=route.id,
                raw_address=stop.raw_address,
                address_key=None,  # separadas de propósito: não reagrupar
                complements=[complements[i]] if i < len(complements) else [],
                package_count=1,
                location=point_wkt(stop.lon, stop.lat) if stop.lon is not None else None,
                geocode_source=stop.geocode_source,
                geocode_confidence=stop.geocode_confidence,
                geocode_label=stop.geocode_label,
                district=stop.district,
                needs_review=stop.needs_review,
                service_time_s=stop.service_time_s,
                priority=stop.priority,
                time_window_start=stop.time_window_start,
                time_window_end=stop.time_window_end,
            )
        )
    stop.package_count = 1
    stop.complements = complements[:1]
    stop.address_key = None
    session.add_all(created)
    invalidate_order(route)
    await session.flush()
    for s in [stop, *created]:
        await session.refresh(s)
    return [stop, *created]
