"""Autenticação (doc §16).

Etapa 1: modo "dev" — todas as requisições são do usuário de teste fixo (ou do usuário
indicado no cabeçalho X-Dev-User, útil nos testes). O Firebase entra na etapa 3 e substitui
só esta função: o resto da API já recebe o usuário por aqui.
"""

import uuid

from fastapi import Depends, Header
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import get_settings
from app.core.errors import DomainError
from app.db import get_session
from app.models import User

DEV_USER = "dev"


class InvalidToken(DomainError):
    status_code = 401
    code = "invalid_token"


async def current_user(
    session: AsyncSession = Depends(get_session),
    x_dev_user: str | None = Header(default=None),
) -> User:
    if get_settings().auth_mode != "dev":
        raise InvalidToken("only dev auth is implemented (Firebase comes in stage 3)")
    uid = x_dev_user or DEV_USER
    user = (
        await session.execute(select(User).where(User.firebase_uid == uid))
    ).scalar_one_or_none()
    if user is None:
        user = User(id=uuid.uuid4(), firebase_uid=uid, display_name=uid, country="BR")
        session.add(user)
        await session.flush()
    return user
