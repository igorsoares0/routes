from dataclasses import dataclass
from typing import Protocol


@dataclass(frozen=True)
class GeocodeResult:
    lon: float
    lat: float
    label: str
    district: str | None
    confidence: float
    source: str  # "here", "cache", ...
    result_type: str  # "houseNumber", "street", "locality", ...


class Geocoder(Protocol):
    async def geocode(
        self, query: str, near: tuple[float, float] | None = None
    ) -> GeocodeResult | None:
        """near = (lon, lat) para orientar a busca para a região da rota."""
        ...


@dataclass(frozen=True)
class Suggestion:
    """Uma sugestão do autocompletar (RF-11)."""

    label: str  # "Rua Independência, 1234" ou "Rua Independência"
    district: str | None
    city: str | None
    lon: float | None
    lat: float | None
    kind: str  # "street" (falta o número) | "address"
    number_status: str | None  # "exact" | "approx" | None
    source: str  # "cnefe" | "here"
    text: str  # o que volta para o campo: "Rua Independência, " ou o endereço completo


class Suggester(Protocol):
    async def suggest(
        self, query: str, near: tuple[float, float], country3: str | None, lang: str, limit: int
    ) -> list[Suggestion]: ...
