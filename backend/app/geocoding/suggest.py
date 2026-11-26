"""Autocompletar de endereços (RF-11, doc §14: GET /geocode/suggest), em três camadas:

1. Base local (CNEFE): ruas da cidade da rota, com tolerância a erro de digitação; com número,
   diz se ele existe na base ("exact") ou é aproximado ("approx"). Grátis.
2. HERE Autosuggest: só se a base local não achou nada (ou o país não tem base), com texto de
   4+ letras, até 100 sugestões pagas por usuário/dia e dentro do teto diário global. [calibrar]
3. Nada: o campo segue como texto livre (a geocodificação acontece ao adicionar a parada).
"""

import logging
import uuid
from dataclasses import dataclass

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.config import Settings
from app.core.errors import GeocoderBudgetExceeded, GeocoderUnavailable
from app.geocoding.budget import PgCallBudget
from app.geocoding.local_cnefe import CnefeGeocoder, _title
from app.geocoding.parse_br import fold, parse, split_street
from app.geocoding.types import Suggester, Suggestion

log = logging.getLogger("rotas.suggest")

LIMIT = 6
ISO3 = {
    "BR": "BRA", "US": "USA", "MX": "MEX", "AR": "ARG", "CL": "CHL", "CO": "COL", "PE": "PER",
    "UY": "URY", "PY": "PRY", "BO": "BOL", "EC": "ECU", "PT": "PRT", "ES": "ESP", "CA": "CAN",
    "GB": "GBR", "DE": "DEU", "FR": "FRA", "IT": "ITA", "AU": "AUS",
}  # fmt: skip


@dataclass(frozen=True)
class SuggestResult:
    source: str  # "local" | "here" | "none" | "limit"
    suggestions: list[Suggestion]


class SuggestService:
    def __init__(
        self,
        sm: async_sessionmaker[AsyncSession],
        local: CnefeGeocoder,
        paid: Suggester,
        budget: PgCallBudget,
        settings: Settings,
    ) -> None:
        self._sm = sm
        self._local = local
        self._paid = paid
        self._budget = budget
        self._cfg = settings

    async def suggest(
        self,
        user_id: uuid.UUID,
        query: str,
        near: tuple[float, float],
        country: str,
        lang: str,
    ) -> SuggestResult:
        q = " ".join(query.split())
        if len(q) < 2:
            return SuggestResult("none", [])

        local = await self._suggest_local(q, near)
        if local:
            return SuggestResult("local", local)

        if len(q) < self._cfg.suggest_paid_min_chars:
            return SuggestResult("none", [])
        if not await self._take_user_quota(user_id):
            return SuggestResult("limit", [])
        try:
            await self._budget.reserve(country, 1, source="here_suggest")
            items = await self._paid.suggest(q, near, ISO3.get(country.upper()), lang, LIMIT)
        except GeocoderBudgetExceeded:
            return SuggestResult("limit", [])
        except GeocoderUnavailable as exc:
            log.warning("autosuggest indisponível: %s", exc)
            return SuggestResult("none", [])
        return SuggestResult("here" if items else "none", items)

    # --- camada 1: base local ---

    async def _suggest_local(self, q: str, near: tuple[float, float]) -> list[Suggestion]:
        city = await self._local.nearest_city(near[0], near[1], max_m=30_000)
        if city is None:
            return []
        addr = parse(q, city.name)
        if addr is None:
            return []
        tipo, name = split_street(addr.street)
        if len(name) < 2:
            return []

        async with self._sm() as s:
            rows = (
                await s.execute(
                    text(
                        """
                        SELECT street_type, street_norm, neighborhood,
                               ST_X(center::geometry) AS lon, ST_Y(center::geometry) AS lat
                        FROM street_index
                        WHERE city_code = :c
                          AND (street_norm LIKE :prefix OR street_norm LIKE :word
                               OR street_norm % :name)
                        ORDER BY (street_norm LIKE :prefix) DESC,
                                 (coalesce(street_type, '') = :tipo) DESC,
                                 similarity(street_norm, :name) DESC,
                                 addresses DESC
                        LIMIT :lim
                        """
                    ),
                    {
                        "c": city.code,
                        "name": name,
                        "prefix": f"{name}%",
                        "word": f"% {name}%",
                        "tipo": tipo or "",
                        "lim": LIMIT,
                    },
                )
            ).all()

        city_label = _title(city.name)
        out: list[Suggestion] = []
        for r in rows:
            street = _title(f"{r.street_type or ''} {r.street_norm}".strip())
            district = _title(r.neighborhood) if r.neighborhood else None
            if addr.number is None:
                out.append(
                    Suggestion(
                        label=street,
                        district=district,
                        city=city_label,
                        lon=r.lon,
                        lat=r.lat,
                        kind="street",
                        number_status=None,
                        source="cnefe",
                        text=f"{street}, ",
                    )  # fmt: skip
                )
                continue
            # Com número: confere na base (existe? aproximado?)
            full = f"{street}, {addr.number}, {r.neighborhood or ''}, {city.name}"
            found = await self._local.geocode(full)
            if found is None or found.result_type in ("street", "ambiguous"):
                continue
            status = "exact" if found.result_type == "houseNumber" else "approx"
            label = f"{street}, {addr.number}"
            out.append(
                Suggestion(
                    label=label,
                    district=district,
                    city=city_label,
                    lon=found.lon,
                    lat=found.lat,
                    kind="address",
                    number_status=status,
                    source="cnefe",
                    text=", ".join(p for p in (label, district, city_label) if p),
                )  # fmt: skip
            )
        # Mesma rua+bairro repetida (tipos diferentes na base): fica a primeira
        seen: set[tuple[str, str | None]] = set()
        unique = []
        for sug in out:
            key = (fold(sug.label), sug.district)
            if key not in seen:
                seen.add(key)
                unique.append(sug)
        return unique

    # --- limite por usuário ---

    async def _take_user_quota(self, user_id: uuid.UUID) -> bool:
        """Conta uma sugestão paga para o usuário hoje; False se já chegou no limite."""
        async with self._sm() as s:
            row = await s.execute(
                text(
                    """
                    INSERT INTO usage_daily (user_id, day, suggestions_paid)
                    VALUES (:u, (now() AT TIME ZONE 'America/Sao_Paulo')::date, 1)
                    ON CONFLICT (user_id, day) DO UPDATE
                      SET suggestions_paid = usage_daily.suggestions_paid + 1
                      WHERE usage_daily.suggestions_paid < :cap
                    RETURNING suggestions_paid
                    """
                ),
                {"u": user_id, "cap": self._cfg.suggest_paid_per_user_day},
            )
            ok = row.first() is not None
            await s.commit()
        return ok
