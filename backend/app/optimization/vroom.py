"""Cliente do VROOM (vroom-express). Recebe a matriz pronta, então não depende do roteador."""

from dataclasses import dataclass

import httpx

from app.core.errors import RoutingUnavailable
from app.optimization.valhalla import Matrix

PROFILE = "auto"


@dataclass(frozen=True)
class VroomJob:
    location_index: int  # também é o id do job
    service_s: int
    priority: int = 0  # 0–100 no VROOM
    time_window: tuple[int, int] | None = None  # segundos desde a saída


@dataclass(frozen=True)
class VroomStep:
    location_index: int
    arrival_s: int  # segundos desde a saída


@dataclass(frozen=True)
class VroomSolution:
    jobs: list[VroomStep]  # na ordem otimizada
    end_arrival_s: int | None  # chegada ao ponto final, se houver
    unassigned: list[int]  # location_index das paradas que ficaram de fora


class VroomClient:
    def __init__(self, client: httpx.AsyncClient, base_url: str) -> None:
        self._client = client
        self._url = base_url.rstrip("/") + "/"

    async def solve(
        self, matrix: Matrix, job_indexes: list[int], service_s: list[int], round_trip: bool
    ) -> VroomSolution:
        jobs = [VroomJob(i, svc) for i, svc in zip(job_indexes, service_s, strict=True)]
        return await self.solve_jobs(matrix, jobs, end_index=0 if round_trip else None)

    async def solve_jobs(
        self, matrix: Matrix, jobs: list[VroomJob], end_index: int | None
    ) -> VroomSolution:
        """Índice 0 da matriz = partida. end_index: 0 (volta), índice do ponto final, ou None."""
        body = build_jobs_problem(matrix, jobs, end_index)
        try:
            resp = await self._client.post(self._url, json=body, timeout=120)
        except httpx.HTTPError as exc:
            raise RoutingUnavailable(f"vroom: {type(exc).__name__}") from exc
        is_json = resp.headers.get("content-type", "").startswith("application/json")
        data = resp.json() if is_json else {}
        if resp.status_code >= 400 or data.get("code", 1) != 0:
            detail = data.get("error", resp.text[:300])
            raise RoutingUnavailable(f"vroom: {resp.status_code} {detail}")
        return parse_solution(data)


def build_problem(
    matrix: Matrix, job_indexes: list[int], service_s: list[int], round_trip: bool
) -> dict:
    """O índice 0 da matriz é sempre a partida. id do job = location_index."""
    jobs = [VroomJob(i, svc) for i, svc in zip(job_indexes, service_s, strict=True)]
    return build_jobs_problem(matrix, jobs, 0 if round_trip else None)


def build_jobs_problem(matrix: Matrix, jobs: list[VroomJob], end_index: int | None) -> dict:
    vehicle: dict = {"id": 0, "profile": PROFILE, "start_index": 0}
    if end_index is not None:
        vehicle["end_index"] = end_index
    vroom_jobs = []
    for j in jobs:
        job: dict = {"id": j.location_index, "location_index": j.location_index,
                     "service": j.service_s}  # fmt: skip
        if j.priority:
            job["priority"] = max(0, min(100, j.priority))
        if j.time_window:
            job["time_windows"] = [list(j.time_window)]
        vroom_jobs.append(job)
    return {
        "vehicles": [vehicle],
        "jobs": vroom_jobs,
        "matrices": {PROFILE: {"durations": matrix.durations, "distances": matrix.distances}},
    }


def parse_solution(data: dict) -> VroomSolution:
    steps = data["routes"][0]["steps"] if data.get("routes") else []
    jobs = [VroomStep(s["id"], s["arrival"]) for s in steps if s["type"] == "job"]
    end = next((s["arrival"] for s in steps if s["type"] == "end"), None)
    return VroomSolution(
        jobs=jobs,
        end_arrival_s=end,
        unassigned=[u["id"] for u in data.get("unassigned", [])],
    )
