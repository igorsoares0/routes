"""Garante que a HERE (paga) só é chamada quando precisa, e que o teto diário vale."""

import pytest

from app.core.errors import GeocoderBudgetExceeded
from app.geocoding.service import GeocodeUsage, GeoContext
from app.geocoding.types import GeocodeResult

CTX = GeoContext("Testopolis, RS", -51.15, -29.77)
ADDRS = [
    "Rua A 1",
    "Rua A 1 ap 2",  # mesmo endereço com complemento: uma consulta só
    "Rua Inexistente 9",  # não encontrado: também vai para o cache
    "Rua Vaga 3",  # confiança baixa: também vai para o cache
]


def _answers(fake) -> None:  # type: ignore[no-untyped-def]
    ok = GeocodeResult(-51.15, -29.77, "x", None, 0.95, "here", "houseNumber")
    fake.answers = {"inexistente": None, "vaga": ok.__class__(**{**ok.__dict__, "confidence": 0.3})}
    fake.default = ok


async def test_repeating_the_same_list_costs_nothing(svc, fake_here) -> None:  # type: ignore[no-untyped-def]
    _answers(fake_here)
    first = GeocodeUsage()
    await svc.geocoding.geocode_many(ADDRS, first, CTX)
    assert first.paid_calls == 3 and len(fake_here.calls) == 3

    second = GeocodeUsage()
    stops = await svc.geocoding.geocode_many(ADDRS, second, CTX)
    assert second.paid_calls == 0 and second.cache_hits == 3
    assert len(fake_here.calls) == 3
    assert stops[2].result is None
    assert await svc.budget.used_today() == 3


async def test_budget_blocks_before_calling(svc, fake_here) -> None:  # type: ignore[no-untyped-def]
    _answers(fake_here)
    svc.budget.max_per_day = 2
    with pytest.raises(GeocoderBudgetExceeded):
        await svc.geocoding.geocode_many(ADDRS, GeocodeUsage(), CTX)
    assert fake_here.calls == []  # tudo ou nada: nenhuma chamada paga

    await svc.geocoding.geocode_many(["Rua B 1", "Rua C 2"], GeocodeUsage(), CTX)
    assert len(fake_here.calls) == 2
    with pytest.raises(GeocoderBudgetExceeded):
        await svc.geocoding.geocode_many(["Rua D 1"], GeocodeUsage(), CTX)
    # Já em cache: não conta no teto
    await svc.geocoding.geocode_many(["Rua B 1"], GeocodeUsage(), CTX)


async def test_cnefe_hits_are_free(svc, fake_here) -> None:  # type: ignore[no-untyped-def]
    usage = GeocodeUsage()
    await svc.geocoding.geocode_many(["Rua das Flores 100", "Avenida Brasil 50"], usage, CTX)
    assert usage.local_hits == 2 and usage.paid_calls == 0 and fake_here.calls == []
