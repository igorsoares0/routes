"""Firebase Admin: confere o token de login e exclui usuários (doc §16, §21).

- Conferir token só precisa do id do projeto (o SDK baixa as chaves públicas do Google).
- Excluir usuário precisa da chave de serviço (.secrets/firebase-admin.json, fora do git).
As chamadas do SDK são bloqueantes: rodam em thread (doc §16: "verify_id_token em threadpool").
"""

import asyncio
from dataclasses import dataclass
from pathlib import Path

import firebase_admin
from firebase_admin import auth, credentials

from app.config import get_settings


@dataclass(frozen=True)
class FirebaseIdentity:
    uid: str
    email: str | None
    name: str | None


class InvalidFirebaseToken(Exception):
    pass


_app: firebase_admin.App | None = None


def _get_app() -> firebase_admin.App:
    global _app
    if _app is None:
        cfg = get_settings()
        key = Path(cfg.firebase_credentials_path)
        cred = credentials.Certificate(str(key)) if key.exists() else None
        options = {"projectId": cfg.firebase_project_id} if cfg.firebase_project_id else None
        _app = firebase_admin.initialize_app(cred, options=options, name="rotas")
    return _app


def _verify_sync(token: str) -> FirebaseIdentity:
    try:
        claims = auth.verify_id_token(token, app=_get_app(), check_revoked=False)
    except (ValueError, auth.InvalidIdTokenError, auth.ExpiredIdTokenError) as exc:
        raise InvalidFirebaseToken(type(exc).__name__) from exc
    return FirebaseIdentity(uid=claims["uid"], email=claims.get("email"), name=claims.get("name"))


async def verify_token(token: str) -> FirebaseIdentity:
    return await asyncio.to_thread(_verify_sync, token)


async def delete_user(uid: str) -> None:
    """Remove a conta do Firebase. Já removida = tudo certo."""

    def _delete() -> None:
        try:
            auth.delete_user(uid, app=_get_app())
        except auth.UserNotFoundError:
            pass

    await asyncio.to_thread(_delete)
