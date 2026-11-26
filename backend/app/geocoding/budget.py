"""Teto diário de consultas pagas ao geocodificador (HERE), controlado no Postgres.

Cada consulta paga vira uma linha em geocode_log (paid_call = true, sem endereço — doc §11).
Antes de chamar a HERE, o serviço reserva todas as consultas que vai fazer: a reserva já grava
as linhas. Se não couber no teto do dia, nada é chamado e a API responde
geocoder_budget_exceeded. Um lock consultivo evita que duas requisições estourem o teto juntas.
"""

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.errors import GeocoderBudgetExceeded

_LOCK_KEY = 7_420_001  # pg_advisory_xact_lock: qualquer número fixo do projeto


class PgCallBudget:
    def __init__(self, sm: async_sessionmaker[AsyncSession], max_per_day: int) -> None:
        self._sm = sm
        self.max_per_day = max_per_day

    async def used_today(self) -> int:
        async with self._sm() as s:
            return await _count_today(s)

    async def reserve(self, country: str, n: int, source: str = "here") -> None:
        if n <= 0:
            return
        async with self._sm() as s:
            await s.execute(text("SELECT pg_advisory_xact_lock(:k)"), {"k": _LOCK_KEY})
            used = await _count_today(s)
            if used + n > self.max_per_day:
                raise GeocoderBudgetExceeded(
                    "daily paid geocoding limit reached",
                    used_today=used,
                    needed=n,
                    max_per_day=self.max_per_day,
                )
            await s.execute(
                text(
                    """INSERT INTO geocode_log (country, source, paid_call)
                       SELECT :country, :source, true FROM generate_series(1, :n)"""
                ),
                {"country": country, "n": n, "source": source},
            )
            await s.commit()

    async def log_free(self, country: str, source: str, confidences: list[float]) -> None:
        """Registra geocodificações gratuitas (CNEFE) para métricas, sem endereço."""
        if not confidences:
            return
        async with self._sm() as s:
            await s.execute(
                text(
                    """INSERT INTO geocode_log (country, source, confidence, paid_call)
                       SELECT :country, :source, c, false FROM unnest(CAST(:cs AS real[])) c"""
                ),
                {"country": country, "source": source, "cs": confidences},
            )
            await s.commit()


async def _count_today(s: AsyncSession) -> int:
    # "Hoje" no fuso do Brasil, mesmo critério do teto anterior em arquivo.
    row = await s.execute(
        text(
            """SELECT count(*) FROM geocode_log
               WHERE paid_call AND created_at >=
                 date_trunc('day', now() AT TIME ZONE 'America/Sao_Paulo')
                   AT TIME ZONE 'America/Sao_Paulo'"""
        )
    )
    return int(row.scalar_one())
