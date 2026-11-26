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
