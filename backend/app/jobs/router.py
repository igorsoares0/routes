from datetime import date

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core import plans
from app.core.auth import current_user
from app.core.errors import InvalidState, NotFound
from app.db import get_session
from app.infra import queue
from app.models import Job, Route, User
from app.schemas import JobOut

router = APIRouter(prefix="/v1/jobs", tags=["jobs"])


async def _owned_job(session: AsyncSession, user: User, job_id: int) -> Job:
    job = await session.get(Job, job_id)
    if job is None or job.user_id != user.id:
        raise NotFound("job not found")
    return job


@router.get("/{job_id}", response_model=JobOut)
async def get_job(
    job_id: int, user: User = Depends(current_user), session: AsyncSession = Depends(get_session)
) -> JobOut:
    job = await _owned_job(session, user, job_id)
    return JobOut(id=job.id, kind=job.kind, status=job.status, result=job.result,
                  error="failed" if job.status == "failed" else None)  # fmt: skip


@router.post("/{job_id}/cancel", response_model=JobOut)
async def cancel_job(
    job_id: int, user: User = Depends(current_user), session: AsyncSession = Depends(get_session)
) -> JobOut:
    job = await _owned_job(session, user, job_id)
    if not await queue.cancel(session, job.id):
        raise InvalidState(f"job is {job.status}", status=job.status)
    if job.kind == "optimize_route":
        route = await session.get(Route, job.payload["route_id"])
        if route is not None and route.status == "optimizing":
            route.status = route.resting_status
        if day := job.payload.get("usage_day"):  # cancelada não conta no limite do dia
            await plans.refund_optimization(session, user.id, date.fromisoformat(day))
    await session.refresh(job)
    return JobOut(id=job.id, kind=job.kind, status=job.status, result=job.result)
