"""API v1 de ponta a ponta (doc §14), com banco real e HERE falsa.

Os testes de otimização usam Valhalla e VROOM de verdade (marcados slow).
"""

import pytest

from app.geocoding.types import GeocodeResult
from app.worker import process_one

START = {"lon": -51.1477, "lat": -29.7604}  # centro de São Leopoldo (Testopolis no teste)


async def _route(api, **extra) -> dict:  # type: ignore[no-untyped-def]
    body = {"name": "Terça", "start": START, "end_mode": "return", **extra}
    resp = await api.post("/v1/routes", json=body)
    assert resp.status_code == 201, resp.text
    return resp.json()


async def _add(api, route_id: str, *addresses: str) -> dict:  # type: ignore[no-untyped-def]
    resp = await api.post(
        f"/v1/routes/{route_id}/stops", json={"stops": [{"raw_address": a} for a in addresses]}
    )
    assert resp.status_code == 200, resp.text
    return resp.json()


async def test_create_and_list_routes(api) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api)
    assert route["status"] == "draft" and route["start"] == START
    assert route["timezone"] == "America/Sao_Paulo" and route["country"] == "BR"
    listed = (await api.get("/v1/routes")).json()
    assert [r["id"] for r in listed] == [route["id"]] and listed[0]["stop_count"] == 0
    assert listed[0]["total_distance_m"] is None


async def test_add_stops_groups_same_address(api, fake_here) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api)
    out = await _add(
        api, route["id"],
        "Rua das Flores 100 ap 302", "R. das Flores, 100 apto 101", "Avenida Brasil 50",
    )  # fmt: skip
    assert out["summary"] == {"entries": 3, "stops": 2, "grouped": 1}
    flores = next(s for s in out["stops"] if "Flores" in s["raw_address"])
    assert flores["package_count"] == 2
    assert flores["complements"] == ["ap 302", "apto 101"]
    assert flores["geocode_source"] == "cnefe" and not flores["needs_review"]
    assert flores["label"] == "Rua das Flores, 100" and flores["district"] == "Centro"
    assert fake_here.calls == []  # tudo resolvido pelo CNEFE, sem custo

    # Mesmo endereço numa segunda colagem: soma no grupo existente
    again = await _add(api, route["id"], "Rua das Flores 100 casa 2")
    assert again["summary"]["grouped"] == 1 and again["stops"][0]["package_count"] == 3


async def test_unknown_address_needs_review(api, fake_here) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api)
    out = await _add(api, route["id"], "Rua Que Nao Existe 10")
    stop = out["stops"][0]
    assert stop["location"] is None and stop["needs_review"]
    assert len(fake_here.calls) == 1  # foi à HERE (falsa) porque o CNEFE não achou


async def test_move_pin_becomes_permanent_reference(api, fake_here) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api)
    stop = (await _add(api, route["id"], "Rua Que Nao Existe 10"))["stops"][0]
    pin = {"lon": -51.149, "lat": -29.771}
    resp = await api.patch(f"/v1/stops/{stop['id']}", json={"location": pin, "pin_moved": True})
    assert resp.status_code == 200
    moved = resp.json()
    assert moved["location"] == pin and moved["geocode_source"] == "user_pin"
    assert not moved["needs_review"]

    # RF-22: o mesmo endereço em outra rota já sai com o pino do usuário, sem custo
    calls_before = len(fake_here.calls)
    other = await _route(api, name="Quarta")
    again = (await _add(api, other["id"], "Rua Que Nao Existe 10"))["stops"][0]
    assert again["location"] == pin and len(fake_here.calls) == calls_before


async def test_ungroup_and_delete(api) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api)
    stop = (await _add(api, route["id"], "Rua das Flores 100 ap 1", "Rua das Flores 100 ap 2"))[
        "stops"
    ][0]
    parts = (await api.post(f"/v1/stops/{stop['id']}/ungroup")).json()
    assert [p["package_count"] for p in parts] == [1, 1]
    assert sorted(c for p in parts for c in p["complements"]) == ["ap 1", "ap 2"]
    assert parts[0]["location"] == parts[1]["location"]

    assert (await api.delete(f"/v1/stops/{parts[1]['id']}")).status_code == 204
    full = (await api.get(f"/v1/routes/{route['id']}")).json()
    assert len(full["stops"]) == 1


async def test_route_too_large(api, svc) -> None:  # type: ignore[no-untyped-def]
    svc.settings.max_stops = 2
    try:
        route = await _route(api)
        resp = await api.post(
            f"/v1/routes/{route['id']}/stops",
            json={"stops": [{"raw_address": a} for a in
                            ("Rua das Flores 100", "Avenida Brasil 50", "Rua Scharlau 300")]},
        )  # fmt: skip
        assert resp.status_code == 413 and resp.json()["error"]["code"] == "route_too_large"
    finally:
        svc.settings.max_stops = 250


async def test_errors_follow_catalog(api) -> None:  # type: ignore[no-untyped-def]
    resp = await api.post("/v1/routes", json={"name": ""})
    assert resp.status_code == 400 and resp.json()["error"]["code"] == "validation_error"

    route = await _route(api)
    # Rota de outro usuário: não aparece
    resp = await api.get(f"/v1/routes/{route['id']}", headers={"X-Dev-User": "outra-pessoa"})
    assert resp.status_code == 404 and resp.json()["error"]["code"] == "not_found"

    # Otimizar sem paradas
    resp = await api.post(f"/v1/routes/{route['id']}/optimize")
    assert resp.status_code == 422 and resp.json()["error"]["code"] == "no_geocoded_stops"


async def test_duplicate_and_delete_route(api) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api)
    await _add(api, route["id"], "Rua das Flores 100", "Avenida Brasil 50")
    copy = (await api.post(f"/v1/routes/{route['id']}/duplicate")).json()
    assert copy["name"] == "Terça (cópia)" and len(copy["stops"]) == 2
    assert (await api.delete(f"/v1/routes/{route['id']}")).status_code == 204
    assert [r["id"] for r in (await api.get("/v1/routes")).json()] == [copy["id"]]


async def test_big_list_becomes_job(api, svc, fake_here) -> None:  # type: ignore[no-untyped-def]
    fake_here.default = GeocodeResult(-51.15, -29.77, "x", None, 0.9, "here", "houseNumber")
    route = await _route(api)
    entries = [{"raw_address": f"Rua das Flores {100 + 2 * i}"} for i in range(60)]
    resp = await api.post(f"/v1/routes/{route['id']}/stops", json={"stops": entries})
    assert resp.status_code == 202
    job_id = resp.json()["job_id"]

    assert await process_one(svc)
    job = (await api.get(f"/v1/jobs/{job_id}")).json()
    assert job["status"] == "done" and job["result"]["entries"] == 60
    assert len((await api.get(f"/v1/routes/{route['id']}")).json()["stops"]) == 60


@pytest.mark.slow
async def test_optimize_through_worker(api, svc) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api, departure_at="2026-11-25T08:00:00-03:00")
    await _add(
        api, route["id"],
        "Avenida Unisinos 950", "Rua Scharlau 300", "Rua Feitoria 1000",
        "Rua das Flores 100", "Avenida Brasil 50",
    )  # fmt: skip
    resp = await api.post(f"/v1/routes/{route['id']}/optimize")
    assert resp.status_code == 202
    job_id = resp.json()["job_id"]

    busy = await api.post(f"/v1/routes/{route['id']}/optimize")
    assert busy.status_code == 409 and busy.json()["error"]["details"]["job_id"] == job_id

    assert await process_one(svc)
    job = (await api.get(f"/v1/jobs/{job_id}")).json()
    assert job["status"] == "done", job
    out = (await api.get(f"/v1/routes/{route['id']}")).json()
    assert out["status"] == "optimized"
    assert [s["sequence"] for s in out["stops"]] == [1, 2, 3, 4, 5]
    etas = [s["eta"] for s in out["stops"]]
    assert etas == sorted(etas) and etas[0].startswith("2026-11-25T")
    # Horários no fuso da rota (America/Sao_Paulo), não em UTC
    assert all(e.endswith("-03:00") for e in etas)
    assert out["departure_at"] == "2026-11-25T08:00:00-03:00"
    assert len(out["legs"]) == 6  # partida → 5 paradas → volta
    assert out["legs"][0]["from_stop_id"] is None and out["legs"][-1]["to_stop_id"] is None
    assert 0 < out["total_distance_m"] <= out["original_distance_m"]

    # RF-34: reordenar à mão (inverte a ordem) recalcula trechos e horários
    reversed_ids = [s["id"] for s in reversed(out["stops"])]
    manual = await api.put(f"/v1/routes/{route['id']}/order", json={"stop_ids": reversed_ids})
    assert manual.status_code == 200, manual.text
    m = manual.json()
    assert [s["id"] for s in m["stops"]] == reversed_ids
    assert m["total_distance_m"] >= out["total_distance_m"]

    # Mudou uma parada: a ordem antiga deixa de valer
    stop_id = m["stops"][0]["id"]
    await api.patch(f"/v1/stops/{stop_id}", json={"priority": 50})
    assert (await api.get(f"/v1/routes/{route['id']}")).json()["status"] == "draft"


@pytest.mark.slow
async def test_time_window_that_cannot_be_met_is_unassigned(api, svc) -> None:  # type: ignore[no-untyped-def]
    route = await _route(api, departure_at="2026-11-25T08:00:00-03:00")
    stops = (await _add(api, route["id"], "Rua Scharlau 300", "Rua Feitoria 1000"))["stops"]
    # Janela que já passou quando a rota sai
    await api.patch(
        f"/v1/stops/{stops[0]['id']}",
        json={"time_window_start": "06:00:00", "time_window_end": "07:00:00"},
    )
    await api.post(f"/v1/routes/{route['id']}/optimize")
    assert await process_one(svc)
    out = (await api.get(f"/v1/routes/{route['id']}")).json()
    assert out["unassigned"] == [{"stop_id": stops[0]["id"], "reason": "time_window"}]
