"""Geocodificação local com o CNEFE no banco (mini-base Testopolis) e a cadeia completa."""

from app.db import sessionmaker
from app.geocoding.local_cnefe import CnefeGeocoder
from app.geocoding.service import GeocodeUsage, GeoContext
from app.geocoding.types import GeocodeResult

CITY = "Testopolis - RS"
CTX = GeoContext("Testopolis, RS", -51.15, -29.77)


def q(text: str) -> str:
    return f"{text}, {CITY}"


async def test_exact_number() -> None:
    r = await CnefeGeocoder(sessionmaker()).geocode(q("R. das Flores 110"))
    assert r and (r.lon, r.lat) == (-51.1501, -29.77)
    assert r.result_type == "houseNumber" and r.confidence == 0.95
    assert r.district == "Centro"


async def test_interpolates_same_side() -> None:
    r = await CnefeGeocoder(sessionmaker()).geocode(q("Rua das Flores, 150"))
    assert r and r.result_type == "interpolated"
    assert -51.151 < r.lon < -51.1501


async def test_fuzzy_street_has_lower_confidence() -> None:
    r = await CnefeGeocoder(sessionmaker()).geocode(q("Rua das Floress 100"))
    assert r and r.lon == -51.15 and r.confidence < 0.95


async def test_homonym_street_resolved_by_district() -> None:
    g = CnefeGeocoder(sessionmaker())
    a = await g.geocode(q("Rua Dois, 160, Jardim A"))
    b = await g.geocode(q("Rua Dois, 160, Vila B"))
    assert a and a.lat == -29.78 and a.confidence == 0.95
    assert b and b.lat == -29.8 and b.confidence == 0.95


async def test_homonym_street_without_district_is_ambiguous() -> None:
    r = await CnefeGeocoder(sessionmaker()).geocode(q("Rua Dois 160"))
    assert r and r.result_type == "ambiguous" and r.confidence < 0.7


async def test_no_number_gives_street_only() -> None:
    r = await CnefeGeocoder(sessionmaker()).geocode(q("Rua das Flores, s/n"))
    assert r and r.result_type == "street" and r.confidence < 0.7


async def test_unknown_street_and_other_city() -> None:
    g = CnefeGeocoder(sessionmaker())
    assert await g.geocode(q("Rua Inexistente 10")) is None
    assert await g.geocode("Rua das Flores 100, Outra Cidade - RS") is None


async def test_nearest_city() -> None:
    city = await CnefeGeocoder(sessionmaker()).nearest_city(-51.1502, -29.7701)
    assert city and city.name == "testopolis" and city.uf == "RS"


HERE_DOIS = GeocodeResult(
    lon=-51.12, lat=-29.79, label="Rua Dois, 160", district="Vila B",
    confidence=0.96, source="here", result_type="houseNumber",
)  # fmt: skip


async def test_chain_cnefe_first_here_only_when_needed(svc, fake_here) -> None:  # type: ignore[no-untyped-def]
    fake_here.default = HERE_DOIS
    usage = GeocodeUsage()
    stops = await svc.geocoding.geocode_many(
        ["Rua das Flores 100", "Rua Dois 160", "Rua Desconhecida 5"], usage, CTX
    )
    # Flores: CNEFE resolve, sem custo. Dois (ambígua) e Desconhecida vão para a HERE.
    assert usage.local_hits == 1 and usage.paid_calls == 2
    assert len(fake_here.calls) == 2
    assert stops[0].result and stops[0].result.source == "cnefe"
    assert stops[2].result and stops[2].result.source == "here"


async def test_district_mismatch_flags_here_result(svc, fake_here) -> None:  # type: ignore[no-untyped-def]
    fake_here.default = HERE_DOIS  # HERE acha a "Rua Dois" da Vila B
    stops = await svc.geocoding.geocode_many(
        ["Rua Desconhecida 160, Jardim A"], GeocodeUsage(), CTX
    )
    assert "district_mismatch" in stops[0].review_reasons


async def test_user_pin_wins_over_everything(svc, fake_here) -> None:  # type: ignore[no-untyped-def]
    await svc.geocoding.remember_pin(CTX, "Rua Desconhecida 9", -51.149, -29.771)
    stops = await svc.geocoding.geocode_many(["Rua Desconhecida 9"], GeocodeUsage(), CTX)
    r = stops[0].result
    assert r and (r.lon, r.lat) == (-51.149, -29.771) and not stops[0].needs_review
    assert fake_here.calls == []
