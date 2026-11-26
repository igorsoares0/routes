"""Esquema inicial: tabelas do documento de projeto, seção 11.

Diferenças em relação ao documento (anotadas para virar ADR):
- addresses.street_type: tipo do logradouro separado ("rua", "avenida"). A busca compara o
  nome sem o tipo, para achar "Passagem Paraíba" quando a base tem "Avenida Paraíba".
- geocode_cache.location aceita NULL: guarda também "não encontrado" da HERE, para não
  pagar de novo pela mesma consulta (pedido do dono do produto: evitar gasto repetido).

Revision ID: 0001
Revises:
Create Date: 2026-11-25
"""

from alembic import op

revision = "0001"
down_revision = None
branch_labels = None
depends_on = None

SQL = """
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  firebase_uid TEXT UNIQUE NOT NULL,
  email TEXT,
  display_name TEXT,
  country CHAR(2),
  locale TEXT NOT NULL DEFAULT 'pt-BR',
  pro_until TIMESTAMPTZ,
  pro_status TEXT,
  prefs JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ
);

CREATE TABLE routes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  country CHAR(2),
  timezone TEXT,
  start_location GEOGRAPHY(Point, 4326),
  start_address TEXT,
  end_mode TEXT NOT NULL DEFAULT 'none',
  end_location GEOGRAPHY(Point, 4326),
  end_address TEXT,
  departure_at TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'draft',
  current_leg INT NOT NULL DEFAULT 0,
  total_distance_m INT,
  total_duration_s INT,
  original_distance_m INT,
  started_at TIMESTAMPTZ,
  finished_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ON routes (user_id, created_at DESC);

CREATE TABLE stops (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  route_id UUID NOT NULL REFERENCES routes(id) ON DELETE CASCADE,
  raw_address TEXT NOT NULL,
  address_key TEXT,
  complements TEXT[] NOT NULL DEFAULT '{}',
  package_count INT NOT NULL DEFAULT 1,
  location GEOGRAPHY(Point, 4326),
  geocode_source TEXT,
  geocode_confidence REAL,
  needs_review BOOLEAN NOT NULL DEFAULT false,
  time_window_start TIME,
  time_window_end TIME,
  service_time_s INT NOT NULL DEFAULT 60,
  priority SMALLINT NOT NULL DEFAULT 0,
  sequence INT,
  unassigned_reason TEXT,
  eta TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'pending',
  failure_reason TEXT,
  proof_photo_key TEXT,
  notes TEXT,
  completed_at TIMESTAMPTZ,
  client_updated_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ON stops (route_id, sequence);
CREATE INDEX ON stops (route_id, address_key);

CREATE TABLE route_legs (
  route_id UUID REFERENCES routes(id) ON DELETE CASCADE,
  idx INT,
  from_stop_id UUID,
  to_stop_id UUID,
  polyline6 TEXT NOT NULL,
  distance_m INT NOT NULL,
  duration_s INT NOT NULL,
  PRIMARY KEY (route_id, idx)
);

CREATE TABLE jobs (
  id BIGSERIAL PRIMARY KEY,
  kind TEXT NOT NULL,
  user_id UUID,
  payload JSONB NOT NULL,
  status TEXT NOT NULL DEFAULT 'queued',
  attempts INT NOT NULL DEFAULT 0,
  result JSONB,
  error TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  started_at TIMESTAMPTZ,
  finished_at TIMESTAMPTZ
);
CREATE INDEX ON jobs (status, created_at);
CREATE INDEX ON jobs (user_id, kind, created_at);

CREATE TABLE geocode_cache (
  country CHAR(2),
  normalized_address TEXT,
  location GEOGRAPHY(Point, 4326),
  source TEXT NOT NULL,
  confidence REAL,
  hits INT NOT NULL DEFAULT 1,
  expires_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  -- Spike → definitivo: guarda rótulo, bairro e tipo do resultado para mostrar sem nova consulta
  label TEXT,
  district TEXT,
  result_type TEXT,
  PRIMARY KEY (country, normalized_address)
);
CREATE INDEX ON geocode_cache (expires_at) WHERE expires_at IS NOT NULL;

CREATE TABLE geocode_log (
  id BIGSERIAL PRIMARY KEY,
  country CHAR(2),
  source TEXT,
  confidence REAL,
  paid_call BOOLEAN NOT NULL DEFAULT false,
  duration_ms INT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ON geocode_log (created_at) WHERE paid_call;

CREATE TABLE addresses (
  id BIGSERIAL,
  country CHAR(2) NOT NULL,
  postcode TEXT,
  street_type TEXT,
  street_norm TEXT,
  number TEXT,
  number_int INT,
  neighborhood TEXT,
  city TEXT,
  city_code TEXT,
  location GEOGRAPHY(Point, 4326) NOT NULL,
  source TEXT NOT NULL,
  quality SMALLINT
) PARTITION BY LIST (country);

CREATE TABLE addresses_br PARTITION OF addresses FOR VALUES IN ('BR');
CREATE INDEX ON addresses_br (city_code, street_norm, number_int);
CREATE INDEX ON addresses_br USING gin (street_norm gin_trgm_ops);

CREATE TABLE municipalities (code TEXT PRIMARY KEY, name_norm TEXT, uf CHAR(2));
CREATE INDEX ON municipalities (name_norm);
CREATE TABLE cep_ranges (cep_start CHAR(8), cep_end CHAR(8), city_code TEXT);
CREATE TABLE country_boundaries (country CHAR(2) PRIMARY KEY, geom GEOGRAPHY(MultiPolygon, 4326));

CREATE TABLE country_config (
  country CHAR(2) PRIMARY KEY,
  geocoding_tier TEXT NOT NULL DEFAULT 'paid',
  free_max_stops INT NOT NULL DEFAULT 15,
  enabled BOOLEAN NOT NULL DEFAULT true,
  monthly_paid_budget_usd NUMERIC NOT NULL DEFAULT 20
);
INSERT INTO country_config (country, geocoding_tier) VALUES ('BR', 'cnefe');

CREATE TABLE billing_events (
  id TEXT PRIMARY KEY,
  user_id UUID,
  type TEXT,
  payload JSONB,
  received_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE usage_daily (
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  day DATE,
  optimizations INT NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id, day)
);
"""


def upgrade() -> None:
    for statement in SQL.split(";\n"):
        if statement.strip():
            op.execute(statement)


def downgrade() -> None:
    for table in (
        "usage_daily", "billing_events", "country_config", "country_boundaries", "cep_ranges",
        "municipalities", "addresses", "geocode_log", "geocode_cache", "jobs", "route_legs",
        "stops", "routes", "users",
    ):  # fmt: skip
        op.execute(f"DROP TABLE IF EXISTS {table} CASCADE")
