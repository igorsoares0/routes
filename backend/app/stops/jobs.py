"""Job geocode_stops: listas com mais de 50 entradas são geocodificadas fora da requisição."""

import uuid

from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import NotFound
from app.models import Route
from app.schemas import NewStop
from app.services import Services
from app.stops.service import add_stops


async def run_geocode_stops(session: AsyncSession, svc: Services, payload: dict) -> dict:
    route = await session.get(Route, uuid.UUID(payload["route_id"]), with_for_update=True)
    if route is None:
        raise NotFound("route gone")
    entries = [NewStop(**e) for e in payload["entries"]]
    result = await add_stops(session, svc, route, entries, payload.get("service_time_s"))
    return {"route_id": str(route.id), **result.summary.model_dump()}
