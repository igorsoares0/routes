"""Execução da rota (RF-40 a RF-46) e sincronização offline (doc §15).

A otimização é simulada direto no banco (sem Valhalla/VROOM), exceto nos testes slow.
"""

import os
import uuid

import asyncpg
import httpx
import pytest

from app.worker import process_one

START = {"lon": -51.1477, "lat": -29.7604}
ADDRESSES = ("Rua das Flores 100", "Avenida Brasil 50", "Rua Scharlau 300")


async def _optimized_route(api) -> tuple[str, list[str]]:  # type: ignore[no-untyped-def]
    """Rota com 3 paradas já "otimizadas" (ordem 1, 2, 3 e trechos partida → … → volta)."""
    route = (
        await api.post("/v1/routes", json={"name": "Quarta", "start": START, "end_mode": "return"})
    ).json()
    resp = await api.post(
        f"/v1/routes/{route['id']}/stops",
        json={"stops": [{"raw_address": a} for a in ADDRESSES]},
    )
    stops = [s["id"] for s in resp.json()["stops"]]
    conn = await asyncpg.connect(os.environ["DATABASE_URL"].replace("+asyncpg", ""))
    try:
        for seq, sid in enumerate(stops, start=1):
            await conn.execute("UPDATE stops SET sequence = $1 WHERE id = $2", seq, uuid.UUID(sid))
        nodes = [None, *stops, None]
        for idx, (a, b) in enumerate(zip(nodes, nodes[1:])):  # noqa: B905
            await conn.execute(
                """INSERT INTO route_legs (route_id, idx, from_stop_id, to_stop_id,
                       polyline6, distance_m, duration_s) VALUES ($1, $2, $3, $4, '', 1000, 120)""",
                uuid.UUID(route["id"]), idx,
                uuid.UUID(a) if a else None, uuid.UUID(b) if b else None,
            )  # fmt: skip
        await conn.execute(
            "UPDATE routes SET status = 'optimized', total_distance_m = 4000 WHERE id = $1",
            uuid.UUID(route["id"]),
        )
    finally:
        await conn.close()
    return route["id"], stops


async def _complete(api, stop_id: str, **body) -> httpx.Response:  # type: ignore[no-untyped-def]
    return await api.post(f"/v1/stops/{stop_id}/complete", json=body)


async def _route(api, route_id: str) -> dict:  # type: ignore[no-untyped-def]
    return (await api.get(f"/v1/routes/{route_id}")).json()


async def test_cannot_start_a_route_that_is_not_optimized(api) -> None:  # type: ignore[no-untyped-def]
    route = (await api.post("/v1/routes", json={"name": "X", "start": START})).json()
    resp = await api.post(f"/v1/routes/{route['id']}/start")
    assert resp.status_code == 409 and resp.json()["error"]["code"] == "invalid_state"


async def test_run_a_route_to_the_end(api) -> None:  # type: ignore[no-untyped-def]
    route_id, (a, b, c) = await _optimized_route(api)

    started = await api.post(f"/v1/routes/{route_id}/start")
    assert started.status_code == 200, started.text
    out = started.json()
    assert out["status"] == "in_progress" and out["started_at"].endswith("-03:00")
    assert out["current_leg"] == 0
    again = await api.post(f"/v1/routes/{route_id}/start")  # repetir é seguro
    assert again.json()["started_at"] == out["started_at"]

    done = await _complete(api, a, status="delivered")
    assert done.status_code == 200, done.text
    assert done.json()["status"] == "delivered" and done.json()["completed_at"]
    assert (await _route(api, route_id))["current_leg"] == 1  # trecho até a parada b

    # Não entregue precisa de motivo
    no_reason = await _complete(api, b, status="failed")
    assert no_reason.status_code == 400
    failed = (
        await _complete(api, b, status="failed", failure_reason="absent", notes="Fechado")
    ).json()
    assert failed["failure_reason"] == "absent" and failed["proof_note"] == "Fechado"
    assert failed["notes"] is None  # o recado do cliente não muda

    # Desfazer volta a parada para pendente
    undone = (await _complete(api, b, status="pending")).json()
    assert undone["status"] == "pending" and undone["completed_at"] is None
    assert undone["failure_reason"] is None and undone["proof_note"] is None
    await _complete(api, b, status="skipped")

    # Última parada concluída: a rota encerra sozinha
    await _complete(api, c, status="delivered")
    out = await _route(api, route_id)
    assert out["status"] == "done" and out["finished_at"]
    assert [s["status"] for s in out["stops"]] == ["delivered", "skipped", "delivered"]

    # Desfazer depois do fim reabre a rota
    await _complete(api, c, status="pending")
    out = await _route(api, route_id)
    assert out["status"] == "in_progress" and out["finished_at"] is None
    assert out["current_leg"] == 2  # trecho b → c


async def test_finish_early_keeps_pending_stops(api) -> None:  # type: ignore[no-untyped-def]
    route_id, (a, _, _) = await _optimized_route(api)
    await api.post(f"/v1/routes/{route_id}/start")
    await _complete(api, a, status="delivered")
    out = (await api.post(f"/v1/routes/{route_id}/finish")).json()
    assert out["status"] == "done"
    assert [s["status"] for s in out["stops"]] == ["delivered", "pending", "pending"]


async def test_completing_first_stop_starts_the_route(api) -> None:  # type: ignore[no-untyped-def]
    """O celular pode ter iniciado sem sinal: a conclusão chega antes do "iniciar"."""
    route_id, (a, _, _) = await _optimized_route(api)
    await _complete(api, a, status="delivered", client_updated_at="2026-11-25T09:00:00-03:00")
    out = await _route(api, route_id)
    assert out["status"] == "in_progress"
    assert out["started_at"] == "2026-11-25T09:00:00-03:00"


async def test_older_change_does_not_overwrite_newer(api) -> None:  # type: ignore[no-untyped-def]
    route_id, (a, _, _) = await _optimized_route(api)
    await api.post(f"/v1/routes/{route_id}/start")
    await _complete(api, a, status="delivered", client_updated_at="2026-11-25T09:10:00-03:00")
    late = await _complete(
        api, a, status="failed", failure_reason="absent",
        client_updated_at="2026-11-25T09:05:00-03:00",
    )  # fmt: skip
    assert late.status_code == 200 and late.json()["status"] == "delivered"


async def test_sync_applies_a_batch_in_order(api) -> None:  # type: ignore[no-untyped-def]
    route_id, (a, b, c) = await _optimized_route(api)
    other_route, (foreign, _, _) = await _optimized_route(api)
    # A outra rota passa a ser de outro usuário
    conn = await asyncpg.connect(os.environ["DATABASE_URL"].replace("+asyncpg", ""))
    await api.get("/v1/me", headers={"X-Dev-User": "outro"})
    await conn.execute(
        "UPDATE routes SET user_id = (SELECT id FROM users WHERE firebase_uid = 'outro') "
        "WHERE id = $1",
        uuid.UUID(other_route),
    )
    await conn.close()

    changes = [
        {"id": "c-1", "type": "route.start", "route_id": route_id,
         "client_updated_at": "2026-11-25T08:00:00-03:00"},
        {"id": "c-2", "type": "stop.complete", "stop_id": a, "data": {"status": "delivered"},
         "client_updated_at": "2026-11-25T08:20:00-03:00"},
        {"id": "c-3", "type": "stop.complete", "stop_id": b,
         "data": {"status": "failed", "failure_reason": "refused"},
         "client_updated_at": "2026-11-25T08:40:00-03:00"},
        {"id": "c-4", "type": "stop.complete", "stop_id": foreign, "data": {"status": "delivered"}},
        {"id": "c-5", "type": "stop.complete", "stop_id": c, "data": {"status": "failed"}},
        {"id": "c-6", "type": "stop.complete", "stop_id": a, "data": {"status": "skipped"},
         "client_updated_at": "2026-11-25T08:10:00-03:00"},
    ]  # fmt: skip
    resp = await api.post("/v1/sync", json={"changes": changes})
    assert resp.status_code == 200, resp.text
    results = {r["id"]: r for r in resp.json()["results"]}
    assert [results[f"c-{i}"]["status"] for i in range(1, 7)] == [
        "applied", "applied", "applied", "rejected", "rejected", "stale",
    ]  # fmt: skip
    assert results["c-4"]["error"] == "not_found"
    assert results["c-5"]["error"] == "validation_error"
    assert results["c-6"]["server_updated_at"].startswith("2026-11-25T11:20:00")  # UTC

    out = await _route(api, route_id)
    assert out["status"] == "in_progress"
    assert out["started_at"] == "2026-11-25T08:00:00-03:00"
    assert [s["status"] for s in out["stops"]] == ["delivered", "failed", "pending"]
    assert out["stops"][0]["completed_at"] == "2026-11-25T08:20:00-03:00"

    # Reenvio do mesmo lote (resposta perdida no caminho): nada muda
    again = await api.post("/v1/sync", json={"changes": changes[:3]})
    assert [r["status"] for r in again.json()["results"]] == ["applied"] * 3
    assert [s["status"] for s in (await _route(api, route_id))["stops"]] == [
        "delivered", "failed", "pending",
    ]  # fmt: skip


async def test_proof_photo(api, fake_storage) -> None:  # type: ignore[no-untyped-def]
    route_id, (a, _, _) = await _optimized_route(api)
    me = (await api.get("/v1/me")).json()
    url = await api.post(f"/v1/stops/{a}/photo-url", json={"content_type": "image/webp"})
    assert url.status_code == 200, url.text
    photo = url.json()
    assert photo["key"].startswith(f"proofs/{me['id']}/{route_id}/{a}-")
    assert photo["key"].endswith(".webp") and photo["upload_url"].startswith("http://storage.test/")
    assert fake_storage.uploads == [photo["key"]]

    # Chave de outra pasta não vale
    bad = await _complete(api, a, status="delivered", photo_key="proofs/outro/x.webp")
    assert bad.status_code == 400 and bad.json()["error"]["code"] == "validation_error"

    ok = (await _complete(api, a, status="delivered", photo_key=photo["key"])).json()
    assert ok["has_photo"] is True

    # Excluir a rota apaga as fotos dela; excluir a conta apaga todas
    assert (await api.delete(f"/v1/routes/{route_id}")).status_code == 204
    assert fake_storage.deleted_prefixes == [f"proofs/{me['id']}/{route_id}/"]
    assert (await api.delete("/v1/me")).status_code == 204
    assert fake_storage.deleted_prefixes[-1] == f"proofs/{me['id']}/"


@pytest.mark.slow
async def test_real_storage_upload_and_delete() -> None:
    """MinIO do docker compose: URL pré-assinada aceita a foto; apagar a pasta remove."""
    from app.config import Settings
    from app.infra.storage import PhotoStorage

    cfg = Settings(_env_file=".env", storage_bucket="rotas-proofs-test")  # type: ignore[call-arg]
    storage = PhotoStorage(cfg)
    key = f"proofs/test/{uuid.uuid4()}/a.webp"
    url = await storage.upload_url(key)
    async with httpx.AsyncClient() as client:
        put = await client.put(url, content=b"RIFF0000WEBP", headers={"Content-Type": "image/webp"})
    assert put.status_code == 200, put.text
    assert await storage.delete_prefix(key.rsplit("/", 1)[0] + "/") == 1


@pytest.mark.slow
async def test_reoptimize_remaining_while_running(api, svc) -> None:  # type: ignore[no-untyped-def]
    """Reotimizar no meio da rota: continua em andamento e a numeração segue depois das feitas."""
    route = (
        await api.post("/v1/routes", json={"name": "Q", "start": START, "end_mode": "return"})
    ).json()
    await api.post(
        f"/v1/routes/{route['id']}/stops",
        json={"stops": [{"raw_address": a} for a in (*ADDRESSES, "Rua Feitoria 1000")]},
    )
    await api.post(f"/v1/routes/{route['id']}/optimize")
    assert await process_one(svc)
    first = (await api.post(f"/v1/routes/{route['id']}/start")).json()["stops"][0]
    await _complete(api, first["id"], status="delivered")

    resp = await api.post(
        f"/v1/routes/{route['id']}/optimize",
        json={"mode": "remaining", "from": first["location"]},
    )
    assert resp.status_code == 202, resp.text
    assert await process_one(svc)
    out = await _route(api, route["id"])
    assert out["status"] == "in_progress"
    assert [s["sequence"] for s in out["stops"]] == [1, 2, 3, 4]
    assert out["stops"][0]["id"] == first["id"]
