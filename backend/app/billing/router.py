"""Assinatura: aviso do RevenueCat (POST /v1/webhooks/revenuecat) e consulta pelo app."""

import hmac
from datetime import UTC, datetime, timedelta

from fastapi import APIRouter, Depends, Header, Request
from fastapi.responses import JSONResponse
from sqlalchemy.ext.asyncio import AsyncSession

from app.billing import service
from app.core.auth import current_user
from app.core.errors import BillingUnavailable, NotFound, WebhookUnauthorized
from app.db import get_session
from app.deps import services
from app.models import User
from app.schemas import FakePurchaseIn, PlanOut
from app.services import Services
from app.users.service import plan_out

router = APIRouter(prefix="/v1", tags=["billing"])


@router.post("/webhooks/revenuecat")
async def revenuecat_webhook(
    request: Request,
    authorization: str | None = Header(None),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> JSONResponse:
    """RF-53. Autenticado pelo cabeçalho configurado no painel (comparação em tempo constante)."""
    expected = svc.settings.revenuecat_webhook_auth
    if not expected:
        raise BillingUnavailable("webhook not configured")
    if not hmac.compare_digest((authorization or "").encode(), expected.encode()):
        raise WebhookUnauthorized("bad authorization")
    updated = await service.handle_event(session, svc.revenuecat, await request.json())
    return JSONResponse({"ok": True, "users": updated})


@router.post("/billing/fake", response_model=PlanOut)
async def fake_purchase(
    body: FakePurchaseIn,
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> PlanOut:
    """Só desenvolvimento (BILLING_FAKE=true): "compra" = 7 dias de teste; "expire" = vence."""
    if not svc.settings.billing_fake or svc.revenuecat.enabled:
        raise NotFound("not found")
    now = datetime.now(UTC)
    if body.action == "buy":
        user.pro_until, user.pro_status = now + timedelta(days=7), "in_trial"
    else:
        user.pro_until, user.pro_status = now - timedelta(seconds=1), "expired"
    await session.flush()
    return await plan_out(session, user)


@router.post("/billing/refresh", response_model=PlanOut)
async def refresh(
    user: User = Depends(current_user),
    session: AsyncSession = Depends(get_session),
    svc: Services = Depends(services),
) -> PlanOut:
    """O app chama logo depois de comprar ou restaurar (e ao abrir): não espera o aviso."""
    if svc.revenuecat.enabled:
        await service.refresh_user(svc.revenuecat, user)
        await session.flush()
    return await plan_out(session, user)
