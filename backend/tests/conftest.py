"""Testes com Postgres de verdade, num banco separado (rotas_test).

- O banco de teste é recriado a cada execução (migrações + mini-base CNEFE "Testopolis").
- Nenhum teste chama a HERE: o geocodificador pago é sempre um falso (FakeHere).
- Testes marcados "slow" usam Valhalla e VROOM reais (docker compose up).
"""

import os
from pathlib import Path

ADMIN_URL = os.environ.get("TEST_ADMIN_URL", "postgresql://rotas:rotas@localhost:5440/rotas")
TEST_DB = "rotas_test"
os.environ["DATABASE_URL"] = (
    ADMIN_URL.rsplit("/", 1)[0].replace("postgresql://", "postgresql+asyncpg://") + f"/{TEST_DB}"
)
os.environ["HERE_API_KEY"] = ""  # garantia extra: nunca a chave real nos testes
os.environ["AUTH_MODE"] = "dev"  # login de verdade só nos testes de auth (verificador falso)
os.environ["CITY_HINT"] = "Testopolis, RS"

import asyncpg  # noqa: E402
import httpx  # noqa: E402
import pytest  # noqa: E402
from alembic import command  # noqa: E402
from alembic.config import Config  # noqa: E402

from app.config import get_settings  # noqa: E402
from app.db import dispose  # noqa: E402
from app.geocoding.types import GeocodeResult, Suggestion  # noqa: E402

FIXTURE = Path(__file__).parent / "fixtures" / "4399999_TESTOPOLIS.csv"
BACKEND = Path(__file__).parent.parent


class FakeHere:
    """Geocodificador pago falso: responde o que o teste mandar e conta as chamadas."""

    def __init__(self) -> None:
        self.answers: dict[str, GeocodeResult | None] = {}
        self.default: GeocodeResult | None = None
        self.calls: list[str] = []
        self.suggestions: list[Suggestion] = []
        self.suggest_calls: list[str] = []

    async def geocode(
        self, query: str, near: tuple[float, float] | None = None
    ) -> GeocodeResult | None:
        self.calls.append(query)
        for needle, result in self.answers.items():
            if needle.lower() in query.lower():
                return result
        return self.default

    async def suggest(
        self, query: str, near: tuple[float, float], country3: str | None, lang: str, limit: int
    ) -> list[Suggestion]:
        self.suggest_calls.append(query)
        return self.suggestions


def _run_migrations() -> None:
    cfg = Config(str(BACKEND / "alembic.ini"))
    cfg.set_main_option("script_location", str(BACKEND / "migrations"))
    cfg.attributes["url"] = os.environ["DATABASE_URL"]
    command.upgrade(cfg, "head")


@pytest.fixture(scope="session", autouse=True)
async def database() -> None:
    admin = await asyncpg.connect(ADMIN_URL)
    await admin.execute(f"DROP DATABASE IF EXISTS {TEST_DB} WITH (FORCE)")
    await admin.execute(f"CREATE DATABASE {TEST_DB}")
    await admin.close()

    import asyncio

    await asyncio.to_thread(_run_migrations)

    from scripts.load_cnefe import load

    conn = await asyncpg.connect(os.environ["DATABASE_URL"].replace("+asyncpg", ""))
    await load(conn, "4399999", FIXTURE)
    await conn.execute("REFRESH MATERIALIZED VIEW street_index")
    await conn.close()
    yield
    await dispose()


@pytest.fixture(autouse=True)
async def clean_tables(database: None) -> None:
    conn = await asyncpg.connect(os.environ["DATABASE_URL"].replace("+asyncpg", ""))
    await conn.execute(
        "TRUNCATE users, routes, stops, route_legs, jobs, geocode_cache, geocode_log CASCADE"
    )
    await conn.close()


class FakeStorage:
    """Armazenamento de fotos falso: registra o que a API pediu, sem MinIO/R2."""

    def __init__(self) -> None:
        self.uploads: list[str] = []
        self.deleted_prefixes: list[str] = []

    async def upload_url(self, key: str, content_type: str = "image/webp") -> str:
        self.uploads.append(key)
        return f"http://storage.test/{key}?signed=1"

    async def delete_prefix(self, prefix: str) -> int:
        self.deleted_prefixes.append(prefix)
        return 0


@pytest.fixture
def fake_storage() -> FakeStorage:
    return FakeStorage()


@pytest.fixture
def fake_here() -> FakeHere:
    return FakeHere()


@pytest.fixture
async def svc(fake_here: FakeHere, fake_storage: FakeStorage):  # type: ignore[no-untyped-def]
    from app.services import build_services

    async with httpx.AsyncClient() as client:
        yield build_services(
            get_settings(),
            client,
            paid_geocoder=fake_here,
            paid_suggester=fake_here,
            storage=fake_storage,  # type: ignore[arg-type]
        )


@pytest.fixture
async def api(svc):  # type: ignore[no-untyped-def]
    """Cliente HTTP da API com os serviços de teste (HERE falsa)."""
    from app.deps import services
    from app.main import app

    app.dependency_overrides[services] = lambda: svc
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as client:
        yield client
    app.dependency_overrides.clear()
