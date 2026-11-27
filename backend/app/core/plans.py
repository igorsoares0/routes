"""Limites do plano (doc §17, RF-17, RF-35, RF-50). Único lugar com essas regras.

- Grátis: até `free_max_stops` paradas por rota (por país, em country_config) e
  `free_optimizations_per_day` otimizações por dia.
- Pro (`users.pro_until` no futuro, atualizado pelo webhook do RevenueCat): até `max_stops`
  paradas e um teto alto de otimizações por dia, só contra abuso.
- Paradas contam depois do agrupamento (endereço repetido = uma parada).
- O dia é o do fuso da rota (à meia-noite local o saldo volta).
- A execução da rota nunca é limitada.
"""

import uuid
from dataclasses import dataclass
from datetime import UTC, date, datetime
from zoneinfo import ZoneInfo

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import get_settings
from app.core.errors import PlanLimitOptimizations, PlanLimitStops, RouteTooLarge
from app.models import User


@dataclass(frozen=True)
class Plan:
    pro: bool
    max_stops: int
    optimizations_per_day: int
    pro_until: datetime | None = None


def is_pro(user: User, now: datetime | None = None) -> bool:
    return user.pro_until is not None and user.pro_until > (now or datetime.now(UTC))


async def plan_for(session: AsyncSession, user: User) -> Plan:
    cfg = get_settings()
    if is_pro(user):
        return Plan(True, cfg.max_stops, cfg.pro_optimizations_per_day, user.pro_until)
    row = await session.execute(
        text("SELECT free_max_stops FROM country_config WHERE country = :c"),
        {"c": user.country or cfg.default_country},
    )
    free_stops = row.scalar_one_or_none() or cfg.free_max_stops
    return Plan(False, min(free_stops, cfg.max_stops), cfg.free_optimizations_per_day)


async def plan_of_owner(session: AsyncSession, user_id: uuid.UUID) -> Plan:
    user = await session.get(User, user_id)
    assert user is not None
    return await plan_for(session, user)


def ensure_stops(plan: Plan, total: int) -> None:
    """Grátis passou do limite: 402 (abre o paywall). Pro passou de 250: 413 (doc §14)."""
    if total <= plan.max_stops:
        return
    if plan.pro:
        raise RouteTooLarge(f"max {plan.max_stops} stops", limit=plan.max_stops, current=total)
    raise PlanLimitStops(f"plan allows {plan.max_stops} stops", limit=plan.max_stops, stops=total)


def usage_day(tz: str | None) -> date:
    return datetime.now(ZoneInfo(tz or get_settings().default_timezone)).date()


async def optimizations_used(session: AsyncSession, user_id: uuid.UUID, day: date) -> int:
    row = await session.execute(
        text("SELECT optimizations FROM usage_daily WHERE user_id = :u AND day = :d"),
        {"u": user_id, "d": day},
    )
    return row.scalar_one_or_none() or 0


async def take_optimization(
    session: AsyncSession, user_id: uuid.UUID, plan: Plan, day: date
) -> None:
    """Conta uma otimização no dia; recusa (402) se o plano já esgotou. Atômico."""
    row = await session.execute(
        text(
            """
            INSERT INTO usage_daily (user_id, day, optimizations) VALUES (:u, :d, 1)
            ON CONFLICT (user_id, day) DO UPDATE
              SET optimizations = usage_daily.optimizations + 1
              WHERE usage_daily.optimizations < :cap
            RETURNING optimizations
            """
        ),
        {"u": user_id, "d": day, "cap": plan.optimizations_per_day},
    )
    if row.first() is None:
        raise PlanLimitOptimizations(
            f"plan allows {plan.optimizations_per_day} optimizations per day",
            limit=plan.optimizations_per_day,
        )


async def refund_optimization(session: AsyncSession, user_id: uuid.UUID, day: date) -> None:
    """Otimização cancelada ou que falhou não conta."""
    await session.execute(
        text(
            """UPDATE usage_daily SET optimizations = optimizations - 1
               WHERE user_id = :u AND day = :d AND optimizations > 0"""
        ),
        {"u": user_id, "d": day},
    )
