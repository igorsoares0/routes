"""Cliente do Valhalla: matriz de tempos/distâncias e geometria da rota final.

Coordenadas entram como (lon, lat) e só viram {lat, lon} aqui na borda.
"""

import asyncio
from dataclasses import dataclass

import httpx

from app.core.errors import RoutingUnavailable

Point = tuple[float, float]  # (lon, lat)

# Par sem caminho (ilha, rua isolada): custo alto para o VROOM evitar, não infinito.
UNREACHABLE = 10_000_000


@dataclass(frozen=True)
class Matrix:
    durations: list[list[int]]  # segundos
    distances: list[list[int]]  # metros


@dataclass(frozen=True)
class RouteGeometry:
    legs: list[str]  # polyline com precisão 6, um por trecho
    distance_m: int
    duration_s: int
    leg_stats: list[tuple[int, int]]  # (metros, segundos) por trecho


class ValhallaClient:
    def __init__(
        self,
        client: httpx.AsyncClient,
        base_url: str,
        costing: str = "auto",
        matrix_concurrency: int = 8,
    ) -> None:
        self._client = client
        self._base = base_url.rstrip("/")
        self._costing = costing
        self._sem = asyncio.Semaphore(matrix_concurrency)

    async def matrix(self, points: list[Point]) -> Matrix:
        """Uma requisição 1:N por origem, em paralelo.

        Com o Valhalla configurado em `timedistancematrix` (scripts/tune_valhalla.sh), isso é
        ~4x mais rápido que uma N:N com CostMatrix e não deixa pares "sem caminho" quando a
        parada cai numa via de acesso só para destino (condomínio, estacionamento, campus).
        Medido com 250 paradas: 12 s contra 45 s.
        """
        locs = [_loc(p) for p in points]

        async def row(i: int) -> dict:
            async with self._sem:
                return await self._post(
                    "/sources_to_targets",
                    {
                        "sources": [locs[i]],
                        "targets": locs,
                        "costing": self._costing,
                        "units": "kilometers",
                    },
                )

        rows = await asyncio.gather(*(row(i) for i in range(len(locs))))
        merged = {
            "sources_to_targets": [
                [{**cell, "from_index": i} for cell in data["sources_to_targets"][0]]
                for i, data in enumerate(rows)
            ]
        }
        return parse_matrix(merged, len(points))

    async def route(self, points: list[Point]) -> RouteGeometry:
        data = await self._post(
            "/route",
            {
                "locations": [_loc(p) for p in points],
                "costing": self._costing,
                "units": "kilometers",
                "directions_type": "none",
            },
        )
        trip = data["trip"]
        return RouteGeometry(
            legs=[leg["shape"] for leg in trip["legs"]],
            distance_m=round(trip["summary"]["length"] * 1000),
            duration_s=round(trip["summary"]["time"]),
            leg_stats=[
                (round(leg["summary"]["length"] * 1000), round(leg["summary"]["time"]))
                for leg in trip["legs"]
            ],
        )

    async def _post(self, path: str, body: dict) -> dict:
        try:
            resp = await self._client.post(f"{self._base}{path}", json=body, timeout=60)
        except httpx.HTTPError as exc:
            raise RoutingUnavailable(f"valhalla {path}: {type(exc).__name__}") from exc
        if resp.status_code >= 400:
            raise RoutingUnavailable(f"valhalla {path}: {resp.status_code} {resp.text[:300]}")
        return resp.json()


def _loc(p: Point) -> dict:
    return {"lon": p[0], "lat": p[1]}


def parse_matrix(data: dict, n: int) -> Matrix:
    durations = [[0] * n for _ in range(n)]
    distances = [[0] * n for _ in range(n)]
    for row in data["sources_to_targets"]:
        for cell in row:
            i, j = cell["from_index"], cell["to_index"]
            time, dist = cell.get("time"), cell.get("distance")
            durations[i][j] = UNREACHABLE if time is None else round(time)
            distances[i][j] = UNREACHABLE if dist is None else round(dist * 1000)
    return Matrix(durations=durations, distances=distances)
