"""Execução da rota (RF-40 a RF-46) e sincronização do que foi feito sem sinal (doc §15).

Regras:
- Iniciar: rota otimizada → em andamento. Repetir não faz nada; rota encerrada é reaberta.
- Concluir parada: entregue, não entregue (com motivo), pulada; "pending" desfaz.
  Se a rota ainda não foi iniciada, concluir a primeira parada a inicia (o celular pode ter
  iniciado sem sinal e a ordem de chegada das mudanças não é garantida).
- Conflito: vale a mudança mais recente pelo relógio do celular (client_updated_at).
  Mudança mais antiga que a do servidor volta como "stale" e o app baixa a versão do servidor.
  Mesmo horário = reenvio da mesma mudança: aceita sem efeito novo (idempotente).
- Última parada pendente concluída: a rota é encerrada sozinha. Desfazer reabre.
- Foto: o app envia direto ao armazenamento; a chave só vale dentro da pasta da rota do usuário.
"""

import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import DomainError, InvalidState, NotFound, ValidationError
from app.infra.storage import PhotoStorage
from app.models import Route, RouteLeg, Stop, User
from app.schemas import PhotoUrlOut, StopComplete, SyncChange, SyncIn, SyncOut, SyncResult

CLOCK_SKEW = timedelta(minutes=5)  # relógio do celular adiantado: não aceita "futuro"
EXT = {"image/webp": "webp", "image/jpeg": "jpg"}


def photo_prefix(user_id: uuid.UUID, route_id: uuid.UUID | None = None) -> str:
    return f"proofs/{user_id}/" + (f"{route_id}/" if route_id else "")


def _client_time(t: datetime | None) -> datetime:
    now = datetime.now(UTC)
    if t is None:
        return now
    if t.tzinfo is None:
        t = t.replace(tzinfo=UTC)
    return min(t, now + CLOCK_SKEW)


# --- iniciar e encerrar ---


def start_route(route: Route, at: datetime | None = None) -> None:
    if route.status == "in_progress" or (route.status == "optimizing" and route.started_at):
        return
    if route.status == "done":  # encerrou por engano: reabre
        route.status, route.finished_at = "in_progress", None
        return
    if route.status != "optimized":
        raise InvalidState(f"route is {route.status}", status=route.status)
    route.status = "in_progress"
    route.started_at = _client_time(at)


async def finish_route(session: AsyncSession, route: Route, at: datetime | None = None) -> None:
    """Motorista encerra (pode sobrar parada pendente) ou a última parada foi concluída."""
    if route.status == "done":
        return
    if route.started_at is None:
        raise InvalidState(f"route is {route.status}", status=route.status)
    if route.status == "optimizing":
        raise InvalidState("route is optimizing", status=route.status)
    route.status = "done"
    route.finished_at = _client_time(at)
    route.current_leg = await _next_leg(session, route)


# --- concluir parada ---


@dataclass
class Applied:
    stop: Stop
    applied: bool  # False = mudança mais antiga que a do servidor ("stale")


async def complete_stop(
    session: AsyncSession, user: User, stop: Stop, route: Route, body: StopComplete
) -> Applied:
    at = _client_time(body.client_updated_at)
    if stop.client_updated_at is not None and at < stop.client_updated_at:
        return Applied(stop, applied=False)
    if body.photo_key is not None and not body.photo_key.startswith(
        photo_prefix(user.id, route.id)
    ):
        raise ValidationError("photo_key outside this route", field="photo_key")

    if route.started_at is None:
        start_route(route, at)
    elif route.status == "done" and body.status == "pending":
        route.status, route.finished_at = "in_progress", None

    stop.status = body.status
    stop.failure_reason = body.failure_reason
    if body.status == "pending":
        stop.completed_at, stop.proof_photo_key, stop.proof_note = None, None, None
    else:
        stop.completed_at = at
        stop.proof_photo_key = body.photo_key
        stop.proof_note = body.notes
    stop.client_updated_at = at
    await session.flush()

    if route.status == "in_progress":
        if await _pending_left(session, route) == 0:
            await finish_route(session, route, at)
        else:
            route.current_leg = await _next_leg(session, route)
    return Applied(stop, applied=True)


async def _pending_left(session: AsyncSession, route: Route) -> int:
    """Paradas pendentes que estão na ordem (as não encaixadas não seguram o fim da rota)."""
    q = select(func.count()).where(
        Stop.route_id == route.id, Stop.status == "pending", Stop.sequence.isnot(None)
    )
    return (await session.execute(q)).scalar_one()


async def _next_leg(session: AsyncSession, route: Route) -> int:
    """Trecho que leva à próxima parada pendente (doc §11: routes.current_leg)."""
    q = (
        select(RouteLeg.idx)
        .join(Stop, Stop.id == RouteLeg.to_stop_id)
        .where(RouteLeg.route_id == route.id, Stop.status == "pending")
        .order_by(RouteLeg.idx)
        .limit(1)
    )
    idx = (await session.execute(q)).scalar_one_or_none()
    if idx is not None:
        return idx
    last = select(func.max(RouteLeg.idx)).where(RouteLeg.route_id == route.id)
    return (await session.execute(last)).scalar_one() or 0


# --- foto do comprovante ---


async def photo_upload(
    storage: PhotoStorage, user: User, stop: Stop, content_type: str, ttl: int
) -> PhotoUrlOut:
    name = f"{stop.id}-{uuid.uuid4().hex[:8]}.{EXT[content_type]}"
    key = photo_prefix(user.id, stop.route_id) + name
    url = await storage.upload_url(key, content_type)
    return PhotoUrlOut(key=key, upload_url=url, content_type=content_type, expires_in=ttl)


# --- sincronização em lote ---


async def sync(session: AsyncSession, user: User, body: SyncIn) -> SyncOut:
    """Aplica as mudanças na ordem em que foram feitas. Uma rejeitada não derruba as outras."""
    results: list[SyncResult] = []
    for change in body.changes:
        try:
            async with session.begin_nested():  # cada mudança no seu savepoint
                results.append(await _apply(session, user, change))
        except DomainError as exc:
            results.append(SyncResult(id=change.id, status="rejected", error=exc.code))
    return SyncOut(results=results)


async def _apply(session: AsyncSession, user: User, change: SyncChange) -> SyncResult:
    if change.type == "stop.complete":
        if change.stop_id is None:
            raise ValidationError("stop_id required", field="stop_id")
        stop = await session.get(Stop, change.stop_id)
        route = await session.get(Route, stop.route_id) if stop else None
        if stop is None or route is None or route.user_id != user.id:
            raise NotFound("stop not found")
        try:
            body = StopComplete.model_validate(
                {**change.data, "client_updated_at": change.client_updated_at}
            )
        except ValueError as exc:
            raise ValidationError("invalid stop.complete data") from exc
        done = await complete_stop(session, user, stop, route, body)
        if not done.applied:
            return SyncResult(
                id=change.id, status="stale", server_updated_at=stop.client_updated_at
            )
        return SyncResult(id=change.id, status="applied")

    route = await session.get(Route, change.route_id) if change.route_id else None
    if route is None or route.user_id != user.id:
        raise NotFound("route not found")
    if change.type == "route.start":
        start_route(route, change.client_updated_at)
    else:
        await finish_route(session, route, change.client_updated_at)
    return SyncResult(id=change.id, status="applied")
