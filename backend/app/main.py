from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

import httpx
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.billing.router import router as billing_router
from app.config import get_settings
from app.core.errors import DomainError
from app.db import dispose
from app.geocoding.router import router as geocode_router
from app.jobs.router import router as jobs_router
from app.routes.router import router as routes_router
from app.services import build_services
from app.stops.router import router as stops_router
from app.sync.router import router as sync_router
from app.users.router import router as users_router


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    cfg = get_settings()
    async with httpx.AsyncClient() as client:
        svc = build_services(cfg, client)
        app.state.services = svc
        yield
    await dispose()


app = FastAPI(title="Rotas API", version="0.2.0", lifespan=lifespan)
# Desenvolvimento: o app pode rodar no Chrome (flutter run -d chrome) em porta aleatória.
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(users_router)
app.include_router(routes_router)
app.include_router(stops_router)
app.include_router(jobs_router)
app.include_router(geocode_router)
app.include_router(sync_router)
app.include_router(billing_router)


def _error(status: int, code: str, message: str, details: dict) -> JSONResponse:
    return JSONResponse(
        status_code=status,
        content={"error": {"code": code, "message": message, "details": details}},
    )


@app.exception_handler(DomainError)
async def domain_error_handler(_: Request, exc: DomainError) -> JSONResponse:
    return _error(exc.status_code, exc.code, exc.message, exc.details)


@app.exception_handler(RequestValidationError)
async def validation_handler(_: Request, exc: RequestValidationError) -> JSONResponse:
    """Doc §14: entrada inválida → 400 validation_error, com os campos."""
    fields = [".".join(str(p) for p in e["loc"][1:]) for e in exc.errors()]
    return _error(400, "validation_error", "invalid input", {"fields": fields})


@app.get("/health")
async def health() -> dict:
    return {"status": "ok"}
