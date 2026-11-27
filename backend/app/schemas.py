"""Formatos da API v1 (doc §14). Distâncias em metros, durações em segundos, datas ISO 8601."""

import uuid
from datetime import datetime, time
from typing import Literal

from pydantic import BaseModel, Field, model_validator


class LonLat(BaseModel):
    lon: float = Field(ge=-180, le=180)
    lat: float = Field(ge=-90, le=90)


# --- Usuário (doc §14: /me; RF-02, RF-05) ---


class Prefs(BaseModel):
    units: Literal["km", "mi"] = "km"
    # None = automático (doc §19: Waze se instalado; senão Google Maps; Apple Maps no iOS)
    nav_app: Literal["waze", "google_maps", "apple_maps"] | None = None
    service_time_s: int = Field(default=120, ge=0, le=3600)  # tempo em cada parada
    # "Entregue" abre o comprovante (foto/observação). Desligado: marca direto.
    proof_on_delivery: bool = True


class PrefsPatch(BaseModel):
    units: Literal["km", "mi"] | None = None
    nav_app: Literal["waze", "google_maps", "apple_maps", "auto"] | None = None
    service_time_s: int | None = Field(default=None, ge=0, le=3600)
    proof_on_delivery: bool | None = None


class PlanOut(BaseModel):
    """Plano do usuário: o app mostra "12 de 15 paradas" e abre o paywall sem esperar a API."""

    pro: bool
    pro_until: datetime | None
    pro_status: str | None = None  # active | in_trial | billing_issue | expired
    max_stops: int
    optimizations_per_day: int
    optimizations_today: int


class FakePurchaseIn(BaseModel):
    action: Literal["buy", "expire"]


class UserOut(BaseModel):
    id: uuid.UUID
    email: str | None
    display_name: str | None
    locale: str
    country: str | None
    prefs: Prefs
    plan: PlanOut | None = None
    created_at: datetime


class MePatch(BaseModel):
    display_name: str | None = Field(default=None, max_length=120)
    locale: Literal["pt-BR", "en", "es"] | None = None
    prefs: PrefsPatch | None = None


# --- Rotas ---


class RouteCreate(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    departure_at: datetime | None = None
    start: LonLat | None = None
    start_address: str | None = None
    end_mode: Literal["none", "return", "address"] = "none"
    end: LonLat | None = None
    end_address: str | None = None

    @model_validator(mode="after")
    def check_end(self) -> "RouteCreate":
        if self.end_mode == "address" and not (self.end or self.end_address):
            raise ValueError("end_mode=address needs end or end_address")
        return self


class RoutePatch(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=120)
    departure_at: datetime | None = None
    start: LonLat | None = None
    start_address: str | None = None
    end_mode: Literal["none", "return", "address"] | None = None
    end: LonLat | None = None
    end_address: str | None = None


class StopOut(BaseModel):
    id: uuid.UUID
    raw_address: str
    complements: list[str]
    package_count: int
    location: LonLat | None
    geocode_source: str | None
    geocode_confidence: float | None
    label: str | None  # endereço como foi encontrado ("Rua Independência, 1234")
    district: str | None
    needs_review: bool
    time_window_start: time | None
    time_window_end: time | None
    service_time_s: int
    priority: int
    sequence: int | None
    eta: datetime | None
    status: str
    failure_reason: str | None = None
    has_photo: bool = False
    proof_note: str | None = None  # observação do motorista ao concluir
    notes: str | None  # recado do cliente
    completed_at: datetime | None = None


class LegOut(BaseModel):
    idx: int
    from_stop_id: uuid.UUID | None
    to_stop_id: uuid.UUID | None
    polyline6: str
    distance_m: int
    duration_s: int


class UnassignedOut(BaseModel):
    stop_id: uuid.UUID
    reason: str


class RouteOut(BaseModel):
    id: uuid.UUID
    name: str
    status: str
    country: str | None
    timezone: str | None
    departure_at: datetime | None
    start: LonLat | None
    start_address: str | None
    end_mode: str
    end: LonLat | None
    end_address: str | None
    current_leg: int
    total_distance_m: int | None
    total_duration_s: int | None
    original_distance_m: int | None
    started_at: datetime | None = None
    finished_at: datetime | None = None
    stops: list[StopOut]
    legs: list[LegOut]
    unassigned: list[UnassignedOut]


class RouteSummaryOut(BaseModel):
    id: uuid.UUID
    name: str
    status: str
    departure_at: datetime | None
    stop_count: int
    total_distance_m: int | None
    created_at: datetime


# --- Paradas ---


class SuggestionPick(BaseModel):
    """Sugestão escolhida no autocompletar: a parada entra já localizada, sem nova consulta."""

    lon: float = Field(ge=-180, le=180)
    lat: float = Field(ge=-90, le=90)
    label: str = Field(max_length=300)
    district: str | None = Field(default=None, max_length=120)
    source: Literal["cnefe", "here"]
    number_status: Literal["exact", "approx"] | None = None


class NewStop(BaseModel):
    raw_address: str = Field(min_length=1, max_length=500)
    notes: str | None = Field(default=None, max_length=1000)
    pick: SuggestionPick | None = None


class SuggestionOut(BaseModel):
    label: str
    district: str | None
    city: str | None
    location: LonLat | None
    kind: Literal["street", "address"]
    number_status: str | None
    source: str
    text: str


class SuggestOut(BaseModel):
    source: Literal["local", "here", "none", "limit"]
    suggestions: list[SuggestionOut]


class StopsCreate(BaseModel):
    stops: list[NewStop] = Field(min_length=1, max_length=1000)


class AddSummary(BaseModel):
    entries: int
    stops: int  # paradas criadas ou que receberam pacotes nesta requisição
    grouped: int  # entradas que viraram pacote de uma parada existente


class StopsAdded(BaseModel):
    stops: list[StopOut]
    summary: AddSummary


class StopPatch(BaseModel):
    raw_address: str | None = Field(default=None, min_length=1, max_length=500)
    complements: list[str] | None = None
    notes: str | None = None
    time_window_start: time | None = None
    time_window_end: time | None = None
    service_time_s: int | None = Field(default=None, ge=0, le=3600)
    priority: int | None = Field(default=None, ge=0, le=100)
    package_count: int | None = Field(default=None, ge=1, le=999)
    location: LonLat | None = None
    pin_moved: bool = False


class OrderIn(BaseModel):
    stop_ids: list[uuid.UUID] = Field(min_length=1)


class OptimizeIn(BaseModel):
    mode: Literal["full", "remaining"] = "full"
    from_: LonLat | None = Field(default=None, alias="from")


# --- Jobs ---


class JobAccepted(BaseModel):
    job_id: int
    status: str


class JobOut(BaseModel):
    id: int
    kind: str
    status: str
    result: dict | None
    error: str | None = None


# --- Execução da rota e sincronização (doc §14, §15; RF-40 a RF-46) ---

StopStatus = Literal["pending", "delivered", "failed", "skipped"]  # pending = desfazer
FailureReason = Literal["absent", "not_found", "refused", "other"]


class StopComplete(BaseModel):
    status: StopStatus
    failure_reason: FailureReason | None = None
    notes: str | None = Field(None, max_length=1000)
    photo_key: str | None = Field(None, max_length=300)
    # Quando o motorista tocou no botão (pode ter sido sem sinal). Desempata conflitos.
    client_updated_at: datetime | None = None

    @model_validator(mode="after")
    def _reason(self) -> "StopComplete":
        if self.status == "failed" and self.failure_reason is None:
            raise ValueError("failed needs failure_reason")
        if self.status != "failed":
            self.failure_reason = None
        return self


class PhotoUrlIn(BaseModel):
    content_type: Literal["image/webp", "image/jpeg"] = "image/webp"


class PhotoUrlOut(BaseModel):
    key: str
    upload_url: str
    content_type: str
    expires_in: int


class SyncChange(BaseModel):
    id: str = Field(max_length=64)  # id da mudança no celular, devolvido no resultado
    type: Literal["stop.complete", "route.start", "route.finish"]
    stop_id: uuid.UUID | None = None
    route_id: uuid.UUID | None = None
    data: dict = Field(default_factory=dict)
    client_updated_at: datetime | None = None


class SyncIn(BaseModel):
    changes: list[SyncChange] = Field(max_length=500)


class SyncResult(BaseModel):
    id: str
    status: Literal["applied", "stale", "rejected"]
    server_updated_at: datetime | None = None
    error: str | None = None  # código do catálogo, quando rejeitada


class SyncOut(BaseModel):
    results: list[SyncResult]
