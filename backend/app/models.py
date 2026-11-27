"""Mapeamento ORM das tabelas do doc §11 usadas pela API (o esquema vem das migrações).

Coordenadas: as colunas GEOGRAPHY são escritas com point_wkt(lon, lat) e lidas pelas
propriedades lon/lat (ST_X/ST_Y). Internamente sempre (lon, lat) — doc §10.
"""

import uuid
from datetime import datetime, time

from geoalchemy2 import Geography, Geometry
from sqlalchemy import (
    ARRAY,
    BigInteger,
    Boolean,
    DateTime,
    Float,
    ForeignKey,
    Integer,
    SmallInteger,
    String,
    Text,
    Time,
    cast,
    func,
)
from sqlalchemy.dialects.postgresql import JSONB, UUID
from sqlalchemy.orm import Mapped, column_property, mapped_column

from app.db import Base


def point_wkt(lon: float, lat: float) -> str:
    return f"SRID=4326;POINT({lon} {lat})"


def _x(col):  # type: ignore[no-untyped-def]
    return func.ST_X(cast(col, Geometry))


def _y(col):  # type: ignore[no-untyped-def]
    return func.ST_Y(cast(col, Geometry))


class User(Base):
    __tablename__ = "users"
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, server_default=func.gen_random_uuid()
    )
    firebase_uid: Mapped[str] = mapped_column(Text, unique=True)
    email: Mapped[str | None] = mapped_column(Text)
    display_name: Mapped[str | None] = mapped_column(Text)
    country: Mapped[str | None] = mapped_column(String(2))
    locale: Mapped[str] = mapped_column(Text, server_default="pt-BR")
    prefs: Mapped[dict] = mapped_column(JSONB, server_default="{}")
    pro_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # active | in_trial | billing_issue | expired (webhook do RevenueCat)
    pro_status: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class Route(Base):
    __tablename__ = "routes"
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, server_default=func.gen_random_uuid()
    )
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    name: Mapped[str] = mapped_column(Text)
    country: Mapped[str | None] = mapped_column(String(2))
    timezone: Mapped[str | None] = mapped_column(Text)
    start_location = mapped_column(Geography("POINT", 4326, spatial_index=False), nullable=True)
    start_address: Mapped[str | None] = mapped_column(Text)
    end_mode: Mapped[str] = mapped_column(Text, server_default="none")
    end_location = mapped_column(Geography("POINT", 4326, spatial_index=False), nullable=True)
    end_address: Mapped[str | None] = mapped_column(Text)
    departure_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    status: Mapped[str] = mapped_column(Text, server_default="draft")
    current_leg: Mapped[int] = mapped_column(Integer, server_default="0")
    total_distance_m: Mapped[int | None] = mapped_column(Integer)
    total_duration_s: Mapped[int | None] = mapped_column(Integer)
    original_distance_m: Mapped[int | None] = mapped_column(Integer)
    started_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    finished_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )

    @property
    def resting_status(self) -> str:
        """Status a que a rota volta se a otimização for cancelada ou falhar."""
        return "in_progress" if self.started_at and not self.finished_at else "draft"

    start_lon = column_property(_x(start_location))
    start_lat = column_property(_y(start_location))
    end_lon = column_property(_x(end_location))
    end_lat = column_property(_y(end_location))


class Stop(Base):
    __tablename__ = "stops"
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, server_default=func.gen_random_uuid()
    )
    route_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("routes.id", ondelete="CASCADE"))
    raw_address: Mapped[str] = mapped_column(Text)
    address_key: Mapped[str | None] = mapped_column(Text)
    complements: Mapped[list[str]] = mapped_column(ARRAY(Text), server_default="{}")
    package_count: Mapped[int] = mapped_column(Integer, server_default="1")
    location = mapped_column(Geography("POINT", 4326, spatial_index=False), nullable=True)
    geocode_source: Mapped[str | None] = mapped_column(Text)
    geocode_confidence: Mapped[float | None] = mapped_column(Float)
    geocode_label: Mapped[str | None] = mapped_column(Text)
    district: Mapped[str | None] = mapped_column(Text)
    needs_review: Mapped[bool] = mapped_column(Boolean, server_default="false")
    time_window_start: Mapped[time | None] = mapped_column(Time)
    time_window_end: Mapped[time | None] = mapped_column(Time)
    service_time_s: Mapped[int] = mapped_column(Integer, server_default="60")
    priority: Mapped[int] = mapped_column(SmallInteger, server_default="0")
    sequence: Mapped[int | None] = mapped_column(Integer)
    unassigned_reason: Mapped[str | None] = mapped_column(Text)
    eta: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    status: Mapped[str] = mapped_column(Text, server_default="pending")
    failure_reason: Mapped[str | None] = mapped_column(Text)
    proof_photo_key: Mapped[str | None] = mapped_column(Text)
    proof_note: Mapped[str | None] = mapped_column(Text)  # observação do comprovante
    notes: Mapped[str | None] = mapped_column(Text)
    completed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    client_updated_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.clock_timestamp()
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )

    lon = column_property(_x(location))
    lat = column_property(_y(location))


class RouteLeg(Base):
    __tablename__ = "route_legs"
    route_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("routes.id", ondelete="CASCADE"), primary_key=True
    )
    idx: Mapped[int] = mapped_column(Integer, primary_key=True)
    from_stop_id: Mapped[uuid.UUID | None] = mapped_column(UUID(as_uuid=True))
    to_stop_id: Mapped[uuid.UUID | None] = mapped_column(UUID(as_uuid=True))
    polyline6: Mapped[str] = mapped_column(Text)
    distance_m: Mapped[int] = mapped_column(Integer)
    duration_s: Mapped[int] = mapped_column(Integer)


class Job(Base):
    __tablename__ = "jobs"
    id: Mapped[int] = mapped_column(BigInteger, primary_key=True, autoincrement=True)
    kind: Mapped[str] = mapped_column(Text)
    user_id: Mapped[uuid.UUID | None] = mapped_column(UUID(as_uuid=True))
    payload: Mapped[dict] = mapped_column(JSONB)
    status: Mapped[str] = mapped_column(Text, server_default="queued")
    attempts: Mapped[int] = mapped_column(Integer, server_default="0")
    result: Mapped[dict | None] = mapped_column(JSONB)
    error: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    started_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    finished_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
