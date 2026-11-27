from fastapi import APIRouter, Depends, Response
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth import current_user
from app.db import get_session
from app.deps import services
from app.models import User
from app.schemas import MePatch, UserOut
from app.services import Services
from app.users import service

router = APIRouter(prefix="/v1/me", tags=["me"])


@router.get("", response_model=UserOut)
async def get_me(
    user: User = Depends(current_user), session: AsyncSession = Depends(get_session)
) -> UserOut:
    return service.user_out(user, await service.plan_out(session, user))


@router.patch("", response_model=UserOut)
async def patch_me(
    body: MePatch,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
) -> UserOut:
    user = await service.patch_me(session, user, body)
    return service.user_out(user, await service.plan_out(session, user))


@router.get("/export")
async def export_me(
    user: User = Depends(current_user), session: AsyncSession = Depends(get_session)
) -> dict:
    return await service.export_me(session, user)


@router.delete("", status_code=204)
async def delete_me(
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> Response:
    await service.delete_me(session, user, svc.storage)
    return Response(status_code=204)
