"""Conta do motorista (/v1/me) e login pelo Firebase com verificador falso (doc §16)."""

import pytest

from app.config import get_settings
from app.infra import firebase


async def test_me_defaults_and_locale_from_device(api) -> None:  # type: ignore[no-untyped-def]
    me = (
        await api.get("/v1/me", headers={"Accept-Language": "es-MX,es;q=0.9", "X-Dev-User": "novo"})
    ).json()
    assert me["locale"] == "es" and me["country"] == "BR"
    assert me["prefs"] == {
        "units": "km", "nav_app": None, "service_time_s": 120, "proof_on_delivery": True,
    }  # fmt: skip


async def test_patch_prefs_and_service_time_applies_to_new_stops(api) -> None:  # type: ignore[no-untyped-def]
    resp = await api.patch(
        "/v1/me",
        json={"locale": "en", "prefs": {"units": "mi", "nav_app": "waze", "service_time_s": 300}},
    )
    me = resp.json()
    assert me["locale"] == "en"
    assert me["prefs"] == {
        "units": "mi", "nav_app": "waze", "service_time_s": 300, "proof_on_delivery": True,
    }  # fmt: skip

    # Desligar o comprovante na entrega (ADR-023)
    me = (await api.patch("/v1/me", json={"prefs": {"proof_on_delivery": False}})).json()
    assert me["prefs"]["proof_on_delivery"] is False and me["prefs"]["units"] == "mi"

    # nav_app "auto" volta ao padrão; os outros campos ficam
    me = (await api.patch("/v1/me", json={"prefs": {"nav_app": "auto"}})).json()
    assert me["prefs"]["nav_app"] is None and me["prefs"]["units"] == "mi"

    route = (await api.post("/v1/routes", json={"name": "R"})).json()
    stops = (
        await api.post(
            f"/v1/routes/{route['id']}/stops",
            json={"stops": [{"raw_address": "Rua das Flores 100"}]},
        )
    ).json()["stops"]
    assert stops[0]["service_time_s"] == 300


async def test_invalid_prefs_are_rejected(api) -> None:  # type: ignore[no-untyped-def]
    resp = await api.patch("/v1/me", json={"prefs": {"service_time_s": 99999}})
    assert resp.status_code == 400 and resp.json()["error"]["code"] == "validation_error"


async def test_export_has_account_and_routes(api) -> None:  # type: ignore[no-untyped-def]
    route = (await api.post("/v1/routes", json={"name": "Exportada"})).json()
    await api.post(
        f"/v1/routes/{route['id']}/stops", json={"stops": [{"raw_address": "Avenida Brasil 50"}]}
    )
    data = (await api.get("/v1/me/export")).json()
    assert data["account"]["prefs"]["units"] == "km"
    assert [r["name"] for r in data["routes"]] == ["Exportada"]
    assert data["routes"][0]["stops"][0]["raw_address"] == "Avenida Brasil 50"


async def test_delete_account_removes_data_and_blocks_access(api) -> None:  # type: ignore[no-untyped-def]
    h = {"X-Dev-User": "quem-sai"}
    route = (await api.post("/v1/routes", json={"name": "Some"}, headers=h)).json()
    assert (await api.delete("/v1/me", headers=h)).status_code == 204
    # O mesmo login cria uma conta nova e vazia (a antiga foi anonimizada)
    assert (await api.get("/v1/routes", headers=h)).json() == []
    assert (await api.get(f"/v1/routes/{route['id']}", headers=h)).status_code == 404


@pytest.fixture
def firebase_mode(monkeypatch):  # type: ignore[no-untyped-def]
    """Liga o modo Firebase com verificador falso: token 'ok-<uid>' é válido."""
    deleted: list[str] = []

    async def fake_verify(token: str) -> firebase.FirebaseIdentity:
        if not token.startswith("ok-"):
            raise firebase.InvalidFirebaseToken("bad")
        uid = token[3:]
        return firebase.FirebaseIdentity(uid=uid, email=f"{uid}@exemplo.com", name=uid.title())

    async def fake_delete(uid: str) -> None:
        deleted.append(uid)

    monkeypatch.setattr(get_settings(), "auth_mode", "firebase")
    monkeypatch.setattr(firebase, "verify_token", fake_verify)
    monkeypatch.setattr(firebase, "delete_user", fake_delete)
    return deleted


async def test_firebase_token_required(api, firebase_mode) -> None:  # type: ignore[no-untyped-def]
    resp = await api.get("/v1/me")
    assert resp.status_code == 401 and resp.json()["error"]["code"] == "invalid_token"
    resp = await api.get("/v1/me", headers={"Authorization": "Bearer lixo"})
    assert resp.status_code == 401


async def test_firebase_first_access_creates_user(api, firebase_mode) -> None:  # type: ignore[no-untyped-def]
    h = {"Authorization": "Bearer ok-ana", "Accept-Language": "pt-BR", "X-Country": "br"}
    me = (await api.get("/v1/me", headers=h)).json()
    assert me["email"] == "ana@exemplo.com" and me["display_name"] == "Ana"
    assert me["locale"] == "pt-BR" and me["country"] == "BR"
    # Cada conta vê só as próprias rotas
    await api.post("/v1/routes", json={"name": "da Ana"}, headers=h)
    other = {"Authorization": "Bearer ok-beto"}
    assert (await api.get("/v1/routes", headers=other)).json() == []


async def test_firebase_delete_removes_login(api, firebase_mode) -> None:  # type: ignore[no-untyped-def]
    h = {"Authorization": "Bearer ok-carla"}
    await api.get("/v1/me", headers=h)
    assert (await api.delete("/v1/me", headers=h)).status_code == 204
    assert firebase_mode == ["carla"]
