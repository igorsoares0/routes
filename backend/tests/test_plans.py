"""Limites do plano (doc §17, RF-17, RF-35, RF-50): grátis x Pro.

O usuário padrão dos testes ("dev") é Pro; aqui o grátis é outro (X-Dev-User: gratis).
"""

import os

import asyncpg

START = {"lon": -51.1477, "lat": -29.7604}
FREE = {"X-Dev-User": "gratis"}


async def _sql(query: str, *args) -> None:  # type: ignore[no-untyped-def]
    conn = await asyncpg.connect(os.environ["DATABASE_URL"].replace("+asyncpg", ""))
    try:
        await conn.execute(query, *args)
    finally:
        await conn.close()


async def _route(api, headers=None) -> str:  # type: ignore[no-untyped-def]
    resp = await api.post(
        "/v1/routes", json={"name": "R", "start": START, "end_mode": "return"}, headers=headers
    )
    assert resp.status_code == 201, resp.text
    return resp.json()["id"]


async def _paste(api, route_id: str, addresses, headers=None):  # type: ignore[no-untyped-def]
    return await api.post(
        f"/v1/routes/{route_id}/stops",
        json={"stops": [{"raw_address": a} for a in addresses]},
        headers=headers,
    )


def _flores(n: int) -> list[str]:
    return [f"Rua das Flores {i * 2}" for i in range(1, n + 1)]


async def test_free_plan_on_me(api) -> None:  # type: ignore[no-untyped-def]
    plan = (await api.get("/v1/me", headers=FREE)).json()["plan"]
    assert plan == {
        "pro": False, "pro_until": None, "pro_status": None, "max_stops": 15,
        "optimizations_per_day": 1, "optimizations_today": 0,
    }  # fmt: skip
    pro = (await api.get("/v1/me")).json()["plan"]
    assert pro["pro"] is True and pro["max_stops"] == 250


async def test_free_stop_limit_checked_before_any_geocoding(api, fake_here) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api, FREE)
    resp = await _paste(api, route, [*_flores(15), "Rua Que Nao Existe 9"], FREE)
    assert resp.status_code == 402
    err = resp.json()["error"]
    assert err["code"] == "plan_limit_stops" and err["details"] == {"limit": 15, "stops": 16}
    assert fake_here.calls == []  # nenhuma consulta paga para o que não ia caber
    detail = (await api.get(f"/v1/routes/{route}", headers=FREE)).json()
    assert detail["stops"] == []


async def test_repeated_addresses_count_once(api) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api, FREE)
    # 16 linhas, mas duas são o mesmo endereço (outro apartamento): 15 paradas
    lines = [*_flores(15), "Rua das Flores 2 ap 301"]
    resp = await _paste(api, route, lines, FREE)
    assert resp.status_code == 200, resp.text
    assert resp.json()["summary"] == {"entries": 16, "stops": 15, "grouped": 1}
    # A 16ª parada não cabe; repetir uma que já existe, cabe
    assert (await _paste(api, route, ["Avenida Brasil 50"], FREE)).status_code == 402
    assert (await _paste(api, route, ["Rua das Flores 4 casa 2"], FREE)).status_code == 200


async def test_big_paste_rejected_at_once_without_job(api) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api, FREE)
    resp = await _paste(api, route, _flores(60), FREE)  # acima de 50 iria para job
    assert resp.status_code == 402 and resp.json()["error"]["code"] == "plan_limit_stops"


async def test_one_optimization_per_day_and_cancel_gives_it_back(api) -> None:  # type: ignore[no-untyped-def]
    a, b = await _route(api, FREE), await _route(api, FREE)
    for r in (a, b):
        assert (await _paste(api, r, ["Rua das Flores 100"], FREE)).status_code == 200

    first = await api.post(f"/v1/routes/{a}/optimize", headers=FREE)
    assert first.status_code == 202
    assert (await api.get("/v1/me", headers=FREE)).json()["plan"]["optimizations_today"] == 1

    second = await api.post(f"/v1/routes/{b}/optimize", headers=FREE)
    assert second.status_code == 402
    assert second.json()["error"]["code"] == "plan_limit_optimizations"
    assert second.json()["error"]["details"] == {"limit": 1}
    assert (await api.get(f"/v1/routes/{b}", headers=FREE)).json()["status"] == "draft"

    # Cancelou: não conta
    await api.post(f"/v1/jobs/{first.json()['job_id']}/cancel", headers=FREE)
    assert (await api.get("/v1/me", headers=FREE)).json()["plan"]["optimizations_today"] == 0
    assert (await api.post(f"/v1/routes/{b}/optimize", headers=FREE)).status_code == 202


async def test_pro_has_no_daily_limit(api) -> None:  # type: ignore[no-untyped-def]
    for _ in range(3):
        r = await _route(api)
        await _paste(api, r, _flores(20))
        assert (await api.post(f"/v1/routes/{r}/optimize")).status_code == 202


async def test_expired_pro_falls_back_to_free(api) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api)
    assert (await _paste(api, route, _flores(20))).status_code == 200
    await _sql("UPDATE users SET pro_until = now() - interval '1 day', pro_status = 'expired'")

    assert (await api.get("/v1/me")).json()["plan"]["pro"] is False
    # A rota de 20 paradas, feita quando era Pro: abre, mas não otimiza nem duplica
    assert (await api.get(f"/v1/routes/{route}")).status_code == 200
    opt = await api.post(f"/v1/routes/{route}/optimize")
    assert opt.status_code == 402 and opt.json()["error"]["code"] == "plan_limit_stops"
    dup = await api.post(f"/v1/routes/{route}/duplicate")
    assert dup.status_code == 402
    # E o limite de paradas não gastou a otimização do dia
    assert (await api.get("/v1/me")).json()["plan"]["optimizations_today"] == 0
