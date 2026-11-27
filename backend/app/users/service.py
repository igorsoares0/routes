"""Conta do motorista: ver, editar preferências (RF-02, RF-05), exportar (RF-04), excluir (RF-03).

Exclusão (doc §21): marca deleted_at, apaga rotas e paradas (fotos no R2 entram na etapa 4),
tira dados pessoais do registro e remove a conta do Firebase. O registro anonimizado sai de
vez no job de retenção (até 30 dias).
"""

import logging
from datetime import UTC, datetime

from sqlalchemy import delete, select, text
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import get_settings
from app.core import plans
from app.infra import firebase
from app.infra.storage import PhotoStorage
from app.models import Job, Route, User
from app.routes.service import route_out
from app.schemas import MePatch, PlanOut, Prefs, UserOut

log = logging.getLogger("rotas.users")


def prefs_of(user: User) -> Prefs:
    """Preferências com os padrões preenchidos (o banco guarda só o que o usuário mudou)."""
    return Prefs(**(user.prefs or {}))


async def plan_out(session: AsyncSession, user: User) -> PlanOut:
    plan = await plans.plan_for(session, user)
    used = await plans.optimizations_used(session, user.id, plans.usage_day(None))
    return PlanOut(
        pro=plan.pro,
        pro_until=plan.pro_until,
        pro_status=user.pro_status if plan.pro else None,
        max_stops=plan.max_stops,
        optimizations_per_day=plan.optimizations_per_day,
        optimizations_today=used,
    )


def user_out(user: User, plan: PlanOut | None = None) -> UserOut:
    return UserOut(
        id=user.id,
        email=user.email,
        display_name=user.display_name,
        locale=user.locale,
        country=user.country,
        prefs=prefs_of(user),
        plan=plan,
        created_at=user.created_at,
    )


async def patch_me(session: AsyncSession, user: User, body: MePatch) -> User:
    if body.display_name is not None:
        user.display_name = body.display_name.strip() or None
    if body.locale is not None:
        user.locale = body.locale
    if body.prefs is not None:
        prefs = dict(user.prefs or {})
        for key, value in body.prefs.model_dump(exclude_unset=True).items():
            if key == "nav_app" and value == "auto":
                prefs.pop("nav_app", None)
            elif value is not None:
                prefs[key] = value
        user.prefs = prefs  # novo dict: o SQLAlchemy só percebe a troca, não a mutação
    await session.flush()
    await session.refresh(user)
    return user


async def export_me(session: AsyncSession, user: User) -> dict:
    """RF-04: conta, preferências, rotas e paradas em JSON."""
    routes = (
        (
            await session.execute(
                select(Route).where(Route.user_id == user.id).order_by(Route.created_at)
            )
        )
        .scalars()
        .all()
    )
    return {
        "exported_at": datetime.now(UTC).isoformat(),
        "account": user_out(user).model_dump(mode="json"),
        "routes": [(await route_out(session, r)).model_dump(mode="json") for r in routes],
    }


async def delete_me(session: AsyncSession, user: User, storage: PhotoStorage | None = None) -> None:
    """RF-03. Os dados saem na hora (inclusive as fotos); a conta do Firebase em seguida."""
    uid = user.firebase_uid
    if storage is not None:
        await storage.delete_prefix(f"proofs/{user.id}/")
    await session.execute(
        delete(Route).where(Route.user_id == user.id)
    )  # paradas e trechos em cascata
    await session.execute(delete(Job).where(Job.user_id == user.id))
    await session.execute(text("DELETE FROM usage_daily WHERE user_id = :u"), {"u": user.id})
    user.deleted_at = datetime.now(UTC)
    user.email = None
    user.display_name = None
    user.prefs = {}
    user.firebase_uid = f"deleted:{user.id}"
    await session.flush()

    if get_settings().auth_mode == "firebase":
        try:
            await firebase.delete_user(uid)
        except Exception as exc:  # noqa: BLE001 — dados já apagados; o login some quando o app sair
            log.warning("não foi possível remover a conta do Firebase: %s", type(exc).__name__)
