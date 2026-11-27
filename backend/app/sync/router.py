"""Execução da rota e sincronização (doc §14: /start, /complete, /photo-url, /sync)."""

import uuid

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth import current_user
from app.db import get_session
from app.deps import services
from app.models import User
from app.routes.service import route_out
from app.schemas import PhotoUrlIn, PhotoUrlOut, RouteOut, StopComplete, StopOut, SyncIn, SyncOut
from app.services import Services
from app.stops.service import owned_route, owned_stop, stop_out
from app.sync import service

router = APIRouter(prefix="/v1", tags=["execution"])


@router.post("/routes/{route_id}/start", response_model=RouteOut)
async def start(
    route_id: uuid.UUID,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> RouteOut:
    """RF-40. Repetir é seguro."""
    route = await owned_route(session, user, route_id)
    service.start_route(route)
    await session.flush()
    await session.refresh(route)
    return await route_out(session, route)


@router.post("/routes/{route_id}/finish", response_model=RouteOut)
async def finish(
    route_id: uuid.UUID,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> RouteOut:
    """RF-46. Encerrar antes do fim: as paradas que sobraram ficam pendentes."""
    route = await owned_route(session, user, route_id)
    await service.finish_route(session, route)
    await session.flush()
    await session.refresh(route)
    return await route_out(session, route)


@router.post("/stops/{stop_id}/complete", response_model=StopOut)
async def complete(
    stop_id: uuid.UUID,
    body: StopComplete,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> StopOut:
    """RF-42. Devolve a parada como ficou no servidor (mesmo se a mudança era antiga)."""
    stop, route = await owned_stop(session, user, stop_id)
    await service.complete_stop(session, user, stop, route, body)
    await session.flush()
    await session.refresh(stop)
    return stop_out(stop, route.timezone)


@router.post("/stops/{stop_id}/photo-url", response_model=PhotoUrlOut)
async def photo_url(
    stop_id: uuid.UUID,
    body: PhotoUrlIn | None = None,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> PhotoUrlOut:
    """RF-43. URL pré-assinada para o app enviar a foto direto ao armazenamento."""
    stop, _ = await owned_stop(session, user, stop_id)
    content_type = (body or PhotoUrlIn()).content_type
    return await service.photo_upload(
        svc.storage, user, stop, content_type, svc.settings.photo_url_ttl_s
    )


@router.post("/sync", response_model=SyncOut)
async def sync(
    body: SyncIn,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> SyncOut:
    """RF-45. Lote de mudanças feitas sem sinal, na ordem em que aconteceram."""
    return await service.sync(session, user, body)
