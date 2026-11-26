"""Autenticação (doc §16).

- Modo "firebase" (padrão do app): o app manda `Authorization: Bearer <token do Firebase>`;
  a API confere o token e cria o usuário no primeiro acesso (upsert por firebase_uid), com
  idioma e país vindos do app (cabeçalhos Accept-Language e X-Country).
- Modo "dev": usuário de teste fixo (ou o do cabeçalho X-Dev-User). Só para testes e para
  rodar sem Firebase; nunca em produção.

O resto da API recebe o usuário por `current_user`: trocar o modo não muda nada fora daqui.
"""

import uuid

from fastapi import Depends, Header
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import get_settings
from app.core.errors import DomainError
from app.db import get_session
from app.infra import firebase
from app.models import User

DEV_USER = "dev"
LOCALES = ("pt-BR", "en", "es")


class InvalidToken(DomainError):
    status_code = 401
    code = "invalid_token"


def locale_from_header(accept_language: str | None) -> str:
    """'pt-BR,pt;q=0.9' → 'pt-BR'; 'es-MX' → 'es'; desconhecido → 'en'."""
    first = (accept_language or "").split(",")[0].strip().lower()
    if first.startswith("pt"):
        return "pt-BR"
    if first.startswith("es"):
        return "es"
    return "en" if first else "pt-BR"


async def current_user(
    session: AsyncSession = Depends(get_session),
    authorization: str | None = Header(default=None),
    accept_language: str | None = Header(default=None),
    x_country: str | None = Header(default=None),
    x_dev_user: str | None = Header(default=None),
) -> User:
    cfg = get_settings()
    if cfg.auth_mode == "dev":
        uid, email, name = x_dev_user or DEV_USER, None, x_dev_user or DEV_USER
    else:
        if not authorization or not authorization.lower().startswith("bearer "):
            raise InvalidToken("missing bearer token")
        try:
            identity = await firebase.verify_token(authorization[7:].strip())
        except firebase.InvalidFirebaseToken as exc:
            raise InvalidToken("invalid or expired token") from exc
        uid, email, name = identity.uid, identity.email, identity.name

    user = (
        await session.execute(select(User).where(User.firebase_uid == uid))
    ).scalar_one_or_none()
    if user is not None and user.deleted_at is not None:
        raise InvalidToken("account deleted")
    if user is None:
        country = (x_country or "").upper()[:2] or cfg.default_country
        user = User(
            id=uuid.uuid4(),
            firebase_uid=uid,
            email=email,
            display_name=name,
            country=country,
            locale=locale_from_header(accept_language),
            prefs={},
        )
        session.add(user)
        # Grava já: outros serviços abrem sessões próprias e precisam enxergar o usuário.
        await session.commit()
    elif email and user.email != email:
        user.email = email
    return user
