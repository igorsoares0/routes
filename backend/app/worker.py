"""Worker: executa os jobs da fila (doc §13). Acordado por NOTIFY, com varredura a cada 5 s.

Uso (a partir de backend/):  PYTHONPATH=. uv run python -m app.worker

- Erros de rede (Valhalla, VROOM, HERE fora): até 3 tentativas com espera crescente.
- Erros de regra (ex.: rota sem paradas): falha na hora, sem nova tentativa.
- optimize_route que falhou de vez devolve a rota para "draft".
- Banco caiu ou reiniciou: espera 5 s e reconecta.
"""

import asyncio
import logging
import uuid
from collections.abc import Awaitable, Callable
from datetime import date

import asyncpg
import httpx
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import get_settings
from app.core import plans
from app.core.errors import DomainError, GeocoderUnavailable, RoutingUnavailable
from app.db import dispose, sessionmaker
from app.infra import queue
from app.models import Route
from app.optimization.jobs import run_optimize
from app.services import Services, build_services
from app.stops.jobs import run_geocode_stops

log = logging.getLogger("rotas.worker")
POLL_S = 5.0
RECONNECT_S = 5.0

Handler = Callable[[AsyncSession, Services, dict], Awaitable[dict]]
HANDLERS: dict[str, Handler] = {
    "optimize_route": lambda s, svc, job: run_optimize(s, svc, job["id"], job["payload"]),
    "geocode_stops": lambda s, svc, job: run_geocode_stops(s, svc, job["payload"]),
}
RETRYABLE = (RoutingUnavailable, GeocoderUnavailable, httpx.HTTPError, OSError)


async def process_one(svc: Services) -> bool:
    """Executa um job, se houver. Devolve False quando a fila está vazia."""
    sm = sessionmaker()
    async with sm() as s:
        job = await queue.claim(s)
        await s.commit()
    if job is None:
        return False

    handler = HANDLERS.get(job["kind"])
    try:
        if handler is None:
            raise DomainError(f"unknown job kind {job['kind']}")
        async with sm() as s:
            result = await handler(s, svc, job)
            await queue.finish(s, job["id"], result)
            await s.commit()
        log.info("job %s %s done", job["id"], job["kind"])
    except Exception as exc:  # noqa: BLE001 — qualquer erro vira falha registrada do job
        attempts = job["attempts"] if isinstance(exc, RETRYABLE) else queue.MAX_ATTEMPTS
        async with sm() as s:
            status = await queue.fail(s, job["id"], attempts, f"{type(exc).__name__}: {exc}")
            if status == "failed" and job["kind"] == "optimize_route":
                route = await s.get(Route, uuid.UUID(job["payload"]["route_id"]))
                if route is not None and route.status == "optimizing":
                    route.status = route.resting_status
                await _refund(s, job)
            await s.commit()
        log.warning("job %s %s → %s (%s)", job["id"], job["kind"], status, exc)
    return True


async def run(stop: asyncio.Event | None = None) -> None:
    """Laço principal. Se o banco cair ou reiniciar, espera e reconecta, sem morrer."""
    cfg = get_settings()
    stop = stop or asyncio.Event()
    dsn = cfg.database_url.replace("postgresql+asyncpg://", "postgresql://")
    async with httpx.AsyncClient() as client:
        svc = build_services(cfg, client)
        while not stop.is_set():
            try:
                await _serve(svc, dsn, stop)
            except (OSError, asyncpg.PostgresError, SQLAlchemyError) as exc:
                log.warning("banco indisponível (%s); tentando de novo em %ss", exc, RECONNECT_S)
                await dispose()
                await asyncio.sleep(RECONNECT_S)
    await dispose()


async def _serve(svc: Services, dsn: str, stop: asyncio.Event) -> None:
    wake = asyncio.Event()
    listener = await asyncpg.connect(dsn)
    try:
        await listener.add_listener(queue.CHANNEL, lambda *_: wake.set())
        log.info("worker pronto")
        while not stop.is_set():
            if listener.is_closed():
                raise OSError("notification connection lost")
            while await process_one(svc):
                pass
            wake.clear()
            try:
                await asyncio.wait_for(wake.wait(), timeout=POLL_S)
            except TimeoutError:
                pass
    finally:
        try:
            await listener.close(timeout=2)
        except Exception:  # noqa: BLE001 — conexão já pode estar morta
            listener.terminate()


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    asyncio.run(run())


async def _refund(session: AsyncSession, job: dict) -> None:
    """Otimização que falhou de vez não conta no limite do dia (RF-35)."""
    day = job["payload"].get("usage_day")
    if day and job.get("user_id"):
        await plans.refund_optimization(session, job["user_id"], date.fromisoformat(day))
