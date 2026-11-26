"""Fila de jobs no Postgres (doc §13, ADR-003: Postgres como fila, sem Redis).

- enqueue: grava o job e avisa o worker com NOTIFY (canal "jobs").
- claim: o worker pega o próximo job com FOR UPDATE SKIP LOCKED (vários workers sem disputa).
- Até 3 tentativas com espera crescente; depois "failed".
"""

import json
import uuid
from typing import Any

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.models import Job

CHANNEL = "jobs"
MAX_ATTEMPTS = 3


async def enqueue(
    session: AsyncSession, kind: str, payload: dict[str, Any], user_id: uuid.UUID | None
) -> Job:
    job = Job(kind=kind, payload=payload, user_id=user_id, status="queued", attempts=0)
    session.add(job)
    await session.flush()
    await session.execute(text("SELECT pg_notify(:ch, :id)"), {"ch": CHANNEL, "id": str(job.id)})
    return job


async def claim(session: AsyncSession) -> dict | None:
    """Pega o próximo job pronto. Jobs que falharam esperam 10 s × tentativas antes de voltar."""
    row = await session.execute(
        text(
            """
            UPDATE jobs SET status = 'running', started_at = now(), attempts = attempts + 1
            WHERE id = (
              SELECT id FROM jobs
              WHERE status = 'queued'
                AND (attempts = 0 OR coalesce(finished_at, created_at)
                     < now() - make_interval(secs => 10 * attempts))
              ORDER BY created_at
              FOR UPDATE SKIP LOCKED
              LIMIT 1)
            RETURNING id, kind, user_id, payload, attempts
            """
        )
    )
    r = row.mappings().first()
    return dict(r) if r else None


async def finish(session: AsyncSession, job_id: int, result: dict[str, Any]) -> None:
    await session.execute(
        text(
            """UPDATE jobs SET status = 'done', result = CAST(:r AS jsonb), finished_at = now(),
                 error = NULL
               WHERE id = :id AND status = 'running'"""
        ),
        {"id": job_id, "r": json.dumps(result)},
    )


async def fail(session: AsyncSession, job_id: int, attempts: int, error: str) -> str:
    """Devolve o status final: 'queued' (vai tentar de novo) ou 'failed'."""
    status = "failed" if attempts >= MAX_ATTEMPTS else "queued"
    await session.execute(
        text(
            """UPDATE jobs SET status = :s, error = :e, finished_at = now()
               WHERE id = :id AND status = 'running'"""
        ),
        {"id": job_id, "s": status, "e": error[:2000]},
    )
    return status


async def cancel(session: AsyncSession, job_id: int) -> bool:
    row = await session.execute(
        text(
            """UPDATE jobs SET status = 'canceled', finished_at = now()
               WHERE id = :id AND status IN ('queued', 'running') RETURNING id"""
        ),
        {"id": job_id},
    )
    return row.first() is not None


async def is_canceled(session: AsyncSession, job_id: int) -> bool:
    row = await session.execute(text("SELECT status FROM jobs WHERE id = :id"), {"id": job_id})
    return row.scalar_one_or_none() == "canceled"
