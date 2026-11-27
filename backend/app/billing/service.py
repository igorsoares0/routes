"""Assinatura: avisos do RevenueCat e atualização do Pro no banco (doc §17, RF-53).

- Aviso: guardado em billing_events (o mesmo id não entra duas vezes), depois o estado de cada
  usuário envolvido é consultado no RevenueCat e gravado em users.pro_until / pro_status.
- Falha ao consultar o RevenueCat: 503, e o RevenueCat reenvia (até 5 vezes, ~80 min).
- app_user_id = users.id. Ids que não são usuários nossos (anônimos do SDK) são ignorados.
"""

import json
import logging
import uuid

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.infra.revenuecat import ProSource
from app.models import User

log = logging.getLogger("rotas.billing")


def _ids(event: dict) -> set[uuid.UUID]:
    raw = [event.get("app_user_id"), event.get("original_app_user_id")]
    for key in ("aliases", "transferred_from", "transferred_to"):
        raw += event.get(key) or []
    out = set()
    for v in raw:
        try:
            out.add(uuid.UUID(str(v)))
        except ValueError:
            continue  # "$RCAnonymousID:..." e afins
    return out


async def handle_event(session: AsyncSession, source: ProSource, body: dict) -> int:
    """Devolve quantos usuários foram atualizados."""
    event = body.get("event") or {}
    event_id = str(event.get("id") or "")
    users = [u for uid in _ids(event) if (u := await session.get(User, uid)) and not u.deleted_at]
    if event_id:
        await session.execute(
            text(
                """INSERT INTO billing_events (id, user_id, type, payload)
                   VALUES (:id, :u, :t, CAST(:p AS jsonb)) ON CONFLICT (id) DO NOTHING"""
            ),
            {
                "id": event_id,
                "u": users[0].id if users else None,
                "t": event.get("type"),
                "p": json.dumps(body),
            },
        )
    if event.get("type") == "TEST":
        return 0
    for user in users:
        await refresh_user(source, user)
    await session.flush()
    log.info("revenuecat %s %s: %d usuário(s)", event.get("type"), event_id, len(users))
    return len(users)


async def refresh_user(source: ProSource, user: User) -> None:
    state = await source.pro_state(str(user.id))
    user.pro_until = state.pro_until
    user.pro_status = state.status
