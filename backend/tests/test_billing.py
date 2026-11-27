"""Assinatura pelo RevenueCat (doc §17, RF-53), com RevenueCat falso."""

import os
from datetime import UTC, datetime, timedelta

import asyncpg
import pytest

from app.infra.revenuecat import LIFETIME, ProState, parse_subscriber

FREE = {"X-Dev-User": "gratis"}
AUTH = "Bearer segredo-do-webhook"


@pytest.fixture
def webhook_on(svc):  # type: ignore[no-untyped-def]
    svc.settings.revenuecat_webhook_auth = AUTH
    yield
    svc.settings.revenuecat_webhook_auth = ""


async def _user_id(api) -> str:  # type: ignore[no-untyped-def]
    return (await api.get("/v1/me", headers=FREE)).json()["id"]


def _event(user_id: str, kind: str = "INITIAL_PURCHASE", event_id: str = "ev-1", **extra) -> dict:
    return {
        "api_version": "1.0",
        "event": {
            "id": event_id, "type": kind, "app_user_id": user_id,
            "original_app_user_id": user_id, "aliases": [user_id],
            "environment": "SANDBOX", "entitlement_ids": ["pro"], **extra,
        },
    }  # fmt: skip


async def _post(api, body: dict, auth: str | None = AUTH):  # type: ignore[no-untyped-def]
    headers = {"Authorization": auth} if auth else {}
    return await api.post("/v1/webhooks/revenuecat", json=body, headers=headers)


async def _plan(api) -> dict:  # type: ignore[no-untyped-def]
    return (await api.get("/v1/me", headers=FREE)).json()["plan"]


async def test_webhook_needs_the_secret(api, webhook_on) -> None:  # type: ignore[no-untyped-def]
    uid = await _user_id(api)
    assert (await _post(api, _event(uid), auth=None)).status_code == 401
    assert (await _post(api, _event(uid), auth="Bearer errado")).status_code == 401
    assert (await _plan(api))["pro"] is False


async def test_webhook_off_when_not_configured(api) -> None:  # type: ignore[no-untyped-def]
    resp = await _post(api, _event(await _user_id(api)))
    assert resp.status_code == 503 and resp.json()["error"]["code"] == "billing_unavailable"


async def test_trial_purchase_unlocks_pro(api, webhook_on, fake_revenuecat) -> None:  # type: ignore[no-untyped-def]
    uid = await _user_id(api)
    until = datetime.now(UTC) + timedelta(days=7)
    fake_revenuecat.states[uid] = ProState(until, "in_trial")
    resp = await _post(api, _event(uid, period_type="TRIAL"))
    assert resp.status_code == 200 and resp.json()["users"] == 1
    plan = await _plan(api)
    assert plan["pro"] is True and plan["max_stops"] == 250

    # Mesmo aviso de novo (o RevenueCat repete): continua certo, guardado uma vez só
    assert (await _post(api, _event(uid))).status_code == 200
    me = await api.get("/v1/me", headers=FREE)
    assert me.json()["plan"]["pro"] is True
    conn = await asyncpg.connect(os.environ["DATABASE_URL"].replace("+asyncpg", ""))
    try:
        rows = await conn.fetch("SELECT type, user_id FROM billing_events WHERE id = 'ev-1'")
    finally:
        await conn.close()
    assert len(rows) == 1 and rows[0]["type"] == "INITIAL_PURCHASE"
    assert str(rows[0]["user_id"]) == uid


async def test_expiration_and_billing_issue(api, webhook_on, fake_revenuecat) -> None:  # type: ignore[no-untyped-def]
    uid = await _user_id(api)
    # Pagamento falhou: a loja ainda dá um prazo, segue Pro
    fake_revenuecat.states[uid] = ProState(datetime.now(UTC) + timedelta(days=3), "billing_issue")
    await _post(api, _event(uid, "BILLING_ISSUE", "ev-2"))
    assert (await _plan(api))["pro"] is True
    # Venceu: volta ao grátis
    fake_revenuecat.states[uid] = ProState(datetime.now(UTC) - timedelta(minutes=1), "expired")
    await _post(api, _event(uid, "EXPIRATION", "ev-3"))
    plan = await _plan(api)
    assert plan["pro"] is False and plan["max_stops"] == 15


async def test_transfer_refreshes_both_accounts(api, webhook_on, fake_revenuecat) -> None:  # type: ignore[no-untyped-def]
    a = await _user_id(api)
    b = (await api.get("/v1/me", headers={"X-Dev-User": "outro"})).json()["id"]
    fake_revenuecat.states[b] = ProState(datetime.now(UTC) + timedelta(days=30), "active")
    body = _event(b, "TRANSFER", "ev-4", transferred_from=[a], transferred_to=[b])
    assert (await _post(api, body)).json()["users"] == 2
    assert set(fake_revenuecat.calls) == {a, b}


async def test_unknown_and_anonymous_ids_are_ignored(api, webhook_on, fake_revenuecat) -> None:  # type: ignore[no-untyped-def]
    body = _event("$RCAnonymousID:abc", event_id="ev-5")
    body["event"]["aliases"] = ["00000000-0000-0000-0000-000000000000"]
    resp = await _post(api, body)
    assert resp.status_code == 200 and resp.json()["users"] == 0
    assert fake_revenuecat.calls == []


async def test_revenuecat_down_asks_for_retry(api, webhook_on, fake_revenuecat) -> None:  # type: ignore[no-untyped-def]
    uid = await _user_id(api)
    fake_revenuecat.down = True
    resp = await _post(api, _event(uid, event_id="ev-6"))
    assert resp.status_code == 503  # o RevenueCat reenvia
    fake_revenuecat.down = False
    fake_revenuecat.states[uid] = ProState(datetime.now(UTC) + timedelta(days=30), "active")
    assert (await _post(api, _event(uid, event_id="ev-6"))).status_code == 200
    assert (await _plan(api))["pro"] is True


async def test_test_event_from_dashboard(api, webhook_on, fake_revenuecat) -> None:  # type: ignore[no-untyped-def]
    resp = await _post(api, _event(await _user_id(api), "TEST", "ev-7"))
    assert resp.status_code == 200 and fake_revenuecat.calls == []


async def test_app_refresh_after_purchase(api, fake_revenuecat) -> None:  # type: ignore[no-untyped-def]
    uid = await _user_id(api)
    fake_revenuecat.states[uid] = ProState(datetime.now(UTC) + timedelta(days=7), "in_trial")
    plan = (await api.post("/v1/billing/refresh", headers=FREE)).json()
    assert plan["pro"] is True and plan["max_stops"] == 250


def test_parse_revenuecat_subscriber() -> None:
    now = datetime(2026, 11, 27, tzinfo=UTC)
    body = {
        "subscriber": {
            "entitlements": {"pro": {
                "expires_date": "2026-12-04T12:00:00Z", "grace_period_expires_date": None,
                "product_identifier": "pro_monthly:mensal", "purchase_date": "2026-11-27T12:00:00Z",
            }},
            "subscriptions": {"pro_monthly": {
                "period_type": "trial", "billing_issues_detected_at": None,
                "expires_date": "2026-12-04T12:00:00Z", "store": "play_store", "is_sandbox": True,
            }},
        }
    }  # fmt: skip
    s = parse_subscriber(body, "pro", now)
    assert s == ProState(datetime(2026, 12, 4, 12, tzinfo=UTC), "in_trial")

    # Pagamento falhou com prazo de tolerância: vale a data maior
    sub = body["subscriber"]
    sub["entitlements"]["pro"]["grace_period_expires_date"] = "2026-12-10T12:00:00Z"
    sub["subscriptions"]["pro_monthly"]["billing_issues_detected_at"] = "2026-12-04T12:00:00Z"
    s = parse_subscriber(body, "pro", now)
    assert s.status == "billing_issue" and s.pro_until == datetime(2026, 12, 10, 12, tzinfo=UTC)

    # Venceu
    assert parse_subscriber(body, "pro", datetime(2027, 1, 1, tzinfo=UTC)).status == "expired"
    # Nunca assinou
    assert parse_subscriber({"subscriber": {"entitlements": {}}}, "pro") == ProState(None, None)
    # Vitalício (sem data de fim)
    sub["entitlements"]["pro"]["expires_date"] = None
    assert parse_subscriber(body, "pro", now).pro_until == LIFETIME


async def test_fake_purchase_only_when_enabled(api, svc, fake_revenuecat) -> None:  # type: ignore[no-untyped-def]
    body = {"action": "buy"}
    fake_revenuecat.enabled = False
    assert (await api.post("/v1/billing/fake", json=body, headers=FREE)).status_code == 404
    svc.settings.billing_fake = True
    try:
        plan = (await api.post("/v1/billing/fake", json=body, headers=FREE)).json()
        assert plan["pro"] is True and plan["max_stops"] == 250
        expire = {"action": "expire"}
        plan = (await api.post("/v1/billing/fake", json=expire, headers=FREE)).json()
        assert plan["pro"] is False
        # Com a loja de verdade ligada, a compra simulada some
        fake_revenuecat.enabled = True
        assert (await api.post("/v1/billing/fake", json=body, headers=FREE)).status_code == 404
    finally:
        svc.settings.billing_fake = False
