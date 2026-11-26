"""Autocompletar (RF-11): base local primeiro, HERE só como reserva e com limites."""

from app.geocoding.types import Suggestion

NEAR = {"lon": -51.1477, "lat": -29.7604}  # Testopolis (mini-base do CNEFE nos testes)


async def _suggest(api, q: str, **h) -> dict:  # type: ignore[no-untyped-def]
    resp = await api.get("/v1/geocode/suggest", params={"q": q, **NEAR}, headers=h)
    assert resp.status_code == 200, resp.text
    return resp.json()


async def test_street_prefix_suggests_street_then_number(api, fake_here) -> None:  # type: ignore[no-untyped-def]
    out = await _suggest(api, "flo")
    assert out["source"] == "local"
    s = out["suggestions"][0]
    assert (s["label"], s["kind"], s["text"]) == ("Rua das Flores", "street", "Rua das Flores, ")
    assert s["district"] == "Centro" and s["city"] == "Testopolis"
    assert fake_here.suggest_calls == []

    exact = (await _suggest(api, "Rua das Flores, 100"))["suggestions"][0]
    assert exact["kind"] == "address" and exact["number_status"] == "exact"
    assert exact["location"] == {"lon": -51.15, "lat": -29.77}
    approx = (await _suggest(api, "Rua das Flores 150"))["suggestions"][0]
    assert approx["number_status"] == "approx"


async def test_homonym_streets_show_each_district(api) -> None:  # type: ignore[no-untyped-def]
    out = await _suggest(api, "Rua Dois 160")
    districts = {s["district"] for s in out["suggestions"]}
    assert districts == {"Jardim A", "Vila B"}
    assert all(s["number_status"] == "exact" for s in out["suggestions"])


async def test_typo_still_finds_street(api) -> None:  # type: ignore[no-untyped-def]
    out = await _suggest(api, "Rua das Floress")
    assert out["source"] == "local"
    assert out["suggestions"][0]["label"] == "Rua das Flores"


async def test_here_only_when_local_finds_nothing(api, fake_here) -> None:  # type: ignore[no-untyped-def]
    fake_here.suggestions = [
        Suggestion(
            "Rua Nova, 10",
            "Centro",
            "Testopolis",
            -51.14,
            -29.76,
            "address",
            "exact",
            "here",
            "Rua Nova, 10, Centro, Testopolis",
        )  # fmt: skip
    ]
    short = await _suggest(api, "zzq")
    assert short["source"] == "none" and fake_here.suggest_calls == []  # menos de 4 letras
    out = await _suggest(api, "Rua Nova 10")
    assert out["source"] == "here" and out["suggestions"][0]["source"] == "here"
    assert fake_here.suggest_calls == ["Rua Nova 10"]


async def test_paid_suggestions_have_a_daily_limit_per_user(api, svc, fake_here) -> None:  # type: ignore[no-untyped-def]
    fake_here.suggestions = []
    svc.settings.suggest_paid_per_user_day = 2
    try:
        for _ in range(2):
            assert (await _suggest(api, "Rua Inexistente"))["source"] == "none"
        assert (await _suggest(api, "Rua Inexistente"))["source"] == "limit"
        assert len(fake_here.suggest_calls) == 2
        # Outro usuário tem a própria cota; a base local nunca tem limite
        other = {"X-Dev-User": "outra"}
        assert (await _suggest(api, "Rua Inexistente", **other))["source"] == "none"
        assert (await _suggest(api, "flo"))["source"] == "local"
    finally:
        svc.settings.suggest_paid_per_user_day = 100


async def test_global_budget_also_applies(api, svc, fake_here) -> None:  # type: ignore[no-untyped-def]
    svc.budget.max_per_day = 0
    try:
        assert (await _suggest(api, "Rua Inexistente"))["source"] == "limit"
        assert fake_here.suggest_calls == []
    finally:
        svc.budget.max_per_day = 300


async def test_picked_suggestion_adds_stop_without_new_lookup(api, fake_here) -> None:  # type: ignore[no-untyped-def]
    route = (await api.post("/v1/routes", json={"name": "R", "start": NEAR})).json()
    pick = {"lon": -51.14, "lat": -29.76, "label": "Rua Nova, 10", "district": "Centro",
            "source": "here", "number_status": "exact"}  # fmt: skip
    resp = await api.post(
        f"/v1/routes/{route['id']}/stops",
        json={"stops": [{"raw_address": "Rua Nova, 10, Centro, Testopolis", "pick": pick}]},
    )
    stop = resp.json()["stops"][0]
    assert stop["location"] == {"lon": -51.14, "lat": -29.76}
    assert stop["label"] == "Rua Nova, 10" and stop["geocode_source"] == "here"
    assert not stop["needs_review"]
    assert fake_here.calls == []  # não pagou de novo
