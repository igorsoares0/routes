"""Geocodificação local com o CNEFE 2022 (IBGE) no Postgres. Grátis.

Doc §12, passo 3 (base local): número exato → interpolação entre vizinhos do mesmo lado →
vizinho próximo → só a rua. Carga: scripts/load_cnefe.py.

Ruas com o mesmo nome em bairros diferentes ("Rua Dois" em cada loteamento) são o principal
erro da HERE. Aqui cada trecho guarda o bairro: se o bairro veio no texto, ele desempata; se
não veio e o número existe em lugares distantes, a parada vai para conferência.
"""

import math
import re
from collections import defaultdict
from dataclasses import dataclass, field

from rapidfuzz import fuzz, process
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.geocoding.parse_br import fold, parse, split_street
from app.geocoding.types import GeocodeResult

# Confianças [calibrar] — alinhadas à tabela do doc §12
CONF_EXACT = 0.95
CONF_INTERP = 0.75
CONF_NEIGHBOR = 0.6
CONF_STREET = 0.4
FUZZY_STREET_PENALTY = 0.1
TYPE_MISMATCH_PENALTY = 0.05
SAME_PLACE_M = 300  # pontos do mesmo número mais longe que isso = ruas homônimas
FUZZY_MIN = 85  # semelhança mínima (0–100) para aceitar nome de rua com erro de digitação

Point = tuple[float, float]  # (lon, lat)


@dataclass(frozen=True)
class City:
    code: str
    name: str  # normalizado: "sao leopoldo"
    uf: str


@dataclass
class _Segment:
    """Uma rua dentro de um bairro."""

    tipo: str
    name: str
    district: str
    numbers: dict[int, list[Point]] = field(default_factory=lambda: defaultdict(list))
    points: list[Point] = field(default_factory=list)

    @property
    def label(self) -> str:
        return _title(f"{self.tipo} {self.name}".strip())

    def centroid(self) -> Point:
        return _mean(self.points)


class CnefeGeocoder:
    def __init__(self, sm: async_sessionmaker[AsyncSession]) -> None:
        self._sm = sm
        self._cities: list[City] | None = None

    async def cities(self) -> list[City]:
        if self._cities is None:
            async with self._sm() as s:
                rows = await s.execute(text("SELECT code, name_norm, uf FROM municipalities"))
                # nomes mais longos primeiro: "dois irmaos" antes de "irmaos"
                self._cities = sorted(
                    (City(r.code, r.name_norm, r.uf) for r in rows), key=lambda c: -len(c.name)
                )
        return self._cities

    async def find_city(self, query: str) -> City | None:
        q = fold(query)
        for city in await self.cities():
            if re.search(rf"\b{re.escape(city.name)}\b", q):
                return city
        return None

    async def nearest_city(self, lon: float, lat: float, max_m: float = 20_000) -> City | None:
        """Cidade da rua mais próxima de um ponto (ex.: a partida da rota).

        Usa o índice de ruas (street_index, com índice espacial), não os milhões de endereços.
        """
        async with self._sm() as s:
            row = await s.execute(
                text(
                    """WITH p AS (SELECT ST_SetSRID(ST_MakePoint(:lon, :lat), 4326)::geography g)
                       SELECT city_code FROM street_index, p
                       WHERE ST_DWithin(center, p.g, :m)
                       ORDER BY center <-> p.g
                       LIMIT 1"""
                ),
                {"lon": lon, "lat": lat, "m": max_m},
            )
            code = row.scalar_one_or_none()
        return next((c for c in await self.cities() if c.code == code), None)

    async def geocode(self, query: str) -> GeocodeResult | None:
        city = await self.find_city(query)
        if city is None:
            return None
        addr = parse(query, city.name)
        if addr is None:
            return None
        tipo, name = split_street(addr.street)
        if not name:
            return None

        async with self._sm() as s:
            segs = await self._segments(s, city.code, name)
            penalty = 0.0
            if not segs:
                fuzzy_name = await self._fuzzy_name(s, city.code, name)
                if fuzzy_name is None:
                    return None
                segs = await self._segments(s, city.code, fuzzy_name)
                penalty += FUZZY_STREET_PENALTY

        # Tipo diferente ("Passagem Paraíba" x "Avenida Paraíba"): prefere o mesmo tipo
        if tipo:
            same_type = [g for g in segs if g.tipo == tipo]
            if same_type:
                segs = same_type
            else:
                penalty += TYPE_MISMATCH_PENALTY

        # Bairro desempata ruas homônimas
        if addr.district and len({g.district for g in segs}) > 1:
            d = fold(addr.district).removeprefix("bairro ")
            by_district = [
                g
                for g in segs
                if fuzz.token_set_ratio(d, g.district.removeprefix("bairro ")) >= FUZZY_MIN
            ]
            if by_district:
                segs = by_district

        if addr.number is None:
            return _street_only(segs, penalty)
        return _house(segs, addr.number, penalty)

    async def _segments(self, s: AsyncSession, city_code: str, name: str) -> list[_Segment]:
        rows = await s.execute(
            text(
                """SELECT street_type, neighborhood, number_int,
                          ST_X(location::geometry) AS lon, ST_Y(location::geometry) AS lat
                   FROM addresses_br WHERE city_code = :c AND street_norm = :n"""
            ),
            {"c": city_code, "n": name},
        )
        segs: dict[tuple[str, str], _Segment] = {}
        for r in rows:
            key = (r.street_type or "", r.neighborhood or "")
            seg = segs.get(key)
            if seg is None:
                seg = segs[key] = _Segment(tipo=key[0], name=name, district=key[1])
            pt = (r.lon, r.lat)
            seg.points.append(pt)
            if r.number_int is not None:
                seg.numbers[r.number_int].append(pt)
        return list(segs.values())

    async def _fuzzy_name(self, s: AsyncSession, city_code: str, name: str) -> str | None:
        rows = await s.execute(
            text(
                """SELECT DISTINCT street_norm FROM addresses_br
                   WHERE city_code = :c AND street_norm % :n LIMIT 50"""
            ),
            {"c": city_code, "n": name},
        )
        names = [r[0] for r in rows]
        match = process.extractOne(name, names, scorer=fuzz.ratio, score_cutoff=FUZZY_MIN)
        return match[0] if match else None


# --- casamento (puro, sem banco) ---


def _house(segs: list[_Segment], n: int, penalty: float) -> GeocodeResult | None:
    exact = [(g, p) for g in segs for p in g.numbers.get(n, [])]
    if exact:
        pts = [p for _, p in exact]
        if _spread_m(pts) <= SAME_PLACE_M:
            return _result(exact[0][0], _mean(pts), n, CONF_EXACT - penalty, "houseNumber")
        # mesmo número em ruas homônimas distantes e o bairro não desempatou
        return _result(exact[0][0], _mean(pts), n, 0.5 - penalty, "ambiguous")

    best: tuple[float, _Segment, Point, str] | None = None
    for g in segs:
        same_side = sorted(k for k in g.numbers if k % 2 == n % 2)
        lower = max((k for k in same_side if k < n), default=None)
        upper = min((k for k in same_side if k > n), default=None)
        if lower is not None and upper is not None and upper - lower <= 200:
            t = (n - lower) / (upper - lower)
            a, b = _mean(g.numbers[lower]), _mean(g.numbers[upper])
            cand = (
                CONF_INTERP,
                g,
                (a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])),
                "interpolated",
            )
        else:
            if not g.numbers:
                continue
            near = min(g.numbers, key=lambda k: abs(k - n))
            if abs(near - n) > 30:
                continue
            cand = (CONF_NEIGHBOR, g, _mean(g.numbers[near]), "neighbor")
        if best is None or cand[0] > best[0]:
            best = cand
    if best is None:
        return _street_only(segs, penalty)
    conf, g, pt, kind = best
    return _result(g, pt, n, conf - penalty, kind)


def _street_only(segs: list[_Segment], penalty: float) -> GeocodeResult | None:
    segs = [g for g in segs if g.points]
    if not segs:
        return None
    cents = [g.centroid() for g in segs]
    conf = CONF_STREET - penalty if _spread_m(cents) <= 1500 else 0.2
    return _result(segs[0], _mean(cents), None, conf, "street")


def _result(g: _Segment, pt: Point, n: int | None, conf: float, kind: str) -> GeocodeResult:
    return GeocodeResult(
        lon=round(pt[0], 6),
        lat=round(pt[1], 6),
        label=f"{g.label}, {n}" if n is not None else g.label,
        district=_title(g.district) or None,
        confidence=round(max(conf, 0.0), 3),
        source="cnefe",
        result_type=kind,
    )


def _title(s: str) -> str:
    small = {"de", "da", "do", "das", "dos", "e"}
    return " ".join(
        w if (w in small and i) else w.capitalize() for i, w in enumerate(s.lower().split())
    )


def _mean(pts: list[Point]) -> Point:
    return (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))


def _spread_m(pts: list[Point]) -> float:
    if len(pts) < 2:
        return 0.0
    c = _mean(pts)
    return 2 * max(_dist_m(c, p) for p in pts)


def _dist_m(a: Point, b: Point) -> float:
    k = 111_320
    dx = (a[0] - b[0]) * k * math.cos(math.radians((a[1] + b[1]) / 2))
    dy = (a[1] - b[1]) * k
    return math.hypot(dx, dy)
