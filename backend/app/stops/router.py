import uuid

from fastapi import APIRouter, Depends, Response
from fastapi.responses import JSONResponse
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth import current_user
from app.db import get_session
from app.deps import services
from app.infra import queue
from app.models import User
from app.schemas import JobAccepted, StopOut, StopPatch, StopsAdded, StopsCreate
from app.services import Services
from app.stops import service
from app.users.service import prefs_of

router = APIRouter(prefix="/v1", tags=["stops"])


@router.post(
    "/routes/{route_id}/stops",
    response_model=StopsAdded,
    responses={202: {"model": JobAccepted}},
)
async def add_stops(
    route_id: uuid.UUID,
    body: StopsCreate,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> StopsAdded | JSONResponse:
    """Até 50 entradas: geocodifica na hora (200). Acima disso: job (202), doc §14."""
    route = await service.owned_route(session, user, route_id)
    service.ensure_editable(route)
    if len(body.stops) > svc.settings.sync_geocode_max_entries:
        # Lista grande vai para job: o limite do plano responde já, não no fim do job
        ctx = await service.route_context(svc, route)
        await service.check_stop_limit(session, route, [e.raw_address for e in body.stops], ctx)
        payload = {
            "route_id": str(route.id),
            "entries": [e.model_dump() for e in body.stops],
            "service_time_s": prefs_of(user).service_time_s,
        }
        job = await queue.enqueue(session, "geocode_stops", payload, user.id)
        return JSONResponse(
            status_code=202, content=JobAccepted(job_id=job.id, status=job.status).model_dump()
        )
    result = await service.add_stops(session, svc, route, body.stops, prefs_of(user).service_time_s)
    return StopsAdded(
        stops=[service.stop_out(s, route.timezone) for s in result.stops], summary=result.summary
    )


@router.patch("/stops/{stop_id}", response_model=StopOut)
async def patch_stop(
    stop_id: uuid.UUID,
    body: StopPatch,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> StopOut:
    stop, route = await service.owned_stop(session, user, stop_id)
    return service.stop_out(
        await service.patch_stop(session, svc, stop, route, body), route.timezone
    )


@router.delete("/stops/{stop_id}", status_code=204)
async def delete_stop(
    stop_id: uuid.UUID,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> Response:
    stop, route = await service.owned_stop(session, user, stop_id)
    await service.delete_stop(session, stop, route)
    return Response(status_code=204)


@router.post("/stops/{stop_id}/ungroup", response_model=list[StopOut])
async def ungroup(
    stop_id: uuid.UUID,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> list[StopOut]:
    stop, route = await service.owned_stop(session, user, stop_id)
    return [
        service.stop_out(s, route.timezone)
        for s in await service.ungroup_stop(session, stop, route)
    ]
