import uuid

from fastapi import APIRouter, Depends, Response
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth import current_user
from app.db import get_session
from app.deps import services
from app.models import User
from app.optimization.jobs import reorder
from app.routes import service
from app.schemas import (
    JobAccepted,
    OptimizeIn,
    OrderIn,
    RouteCreate,
    RouteOut,
    RoutePatch,
    RouteSummaryOut,
)
from app.services import Services
from app.stops.service import owned_route
from app.sync.service import photo_prefix

router = APIRouter(prefix="/v1/routes", tags=["routes"])


@router.get("", response_model=list[RouteSummaryOut])
async def list_routes(
    user: User = Depends(current_user), session: AsyncSession = Depends(get_session)
) -> list[RouteSummaryOut]:
    return await service.list_routes(session, user)


@router.post("", response_model=RouteOut, status_code=201)
async def create_route(
    body: RouteCreate,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> RouteOut:
    route = await service.create_route(session, svc, user, body)
    return await service.route_out(session, route)


@router.get("/{route_id}", response_model=RouteOut)
async def get_route(
    route_id: uuid.UUID,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> RouteOut:
    return await service.route_out(session, await owned_route(session, user, route_id))


@router.patch("/{route_id}", response_model=RouteOut)
async def patch_route(
    route_id: uuid.UUID,
    body: RoutePatch,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> RouteOut:
    route = await owned_route(session, user, route_id)
    route = await service.patch_route(session, svc, route, body)
    return await service.route_out(session, route)


@router.delete("/{route_id}", status_code=204)
async def delete_route(
    route_id: uuid.UUID,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> Response:
    await session.delete(await owned_route(session, user, route_id))
    await session.flush()
    await svc.storage.delete_prefix(photo_prefix(user.id, route_id))  # fotos do comprovante
    return Response(status_code=204)


@router.post("/{route_id}/duplicate", response_model=RouteOut, status_code=201)
async def duplicate_route(
    route_id: uuid.UUID,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> RouteOut:
    copy = await service.duplicate_route(session, user, await owned_route(session, user, route_id))
    return await service.route_out(session, copy)


@router.put("/{route_id}/order", response_model=RouteOut)
async def set_order(
    route_id: uuid.UUID,
    body: OrderIn,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> RouteOut:
    route = await owned_route(session, user, route_id)
    await reorder(session, svc, route, body.stop_ids)
    await session.flush()
    await session.refresh(route)
    return await service.route_out(session, route)


@router.post("/{route_id}/optimize", response_model=JobAccepted, status_code=202)
async def optimize(
    route_id: uuid.UUID,
    body: OptimizeIn | None = None,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> JobAccepted:
    route = await owned_route(session, user, route_id)
    job = await service.request_optimize(session, user, route, body or OptimizeIn())
    return JobAccepted(job_id=job.id, status=job.status)
