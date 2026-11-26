"""Autocompletar (RF-11): índice de ruas e contador de sugestões pagas por usuário.

- street_index: uma linha por rua+bairro+cidade, derivada de addresses (materializada).
  Deixa a busca enquanto se digita rápida sem varrer milhões de endereços. Atualizada por
  scripts/load_cnefe.py depois de cada carga.
- usage_daily.suggestions_paid: sugestões pagas (HERE Autosuggest) por usuário e dia, para o
  limite diário por usuário.

Diferença em relação ao doc §11 (ADR-021 a registrar).

Revision ID: 0004
Revises: 0003
Create Date: 2026-11-26
"""

from alembic import op

revision = "0004"
down_revision = "0003"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        """
        CREATE MATERIALIZED VIEW street_index AS
        SELECT country, city_code, street_type, street_norm, neighborhood,
               count(*) AS addresses,
               ST_Centroid(ST_Collect(location::geometry))::geography AS center
        FROM addresses
        WHERE street_norm IS NOT NULL AND street_norm <> ''
        GROUP BY country, city_code, street_type, street_norm, neighborhood
        """
    )
    op.execute("CREATE INDEX ON street_index USING gin (street_norm gin_trgm_ops)")
    op.execute("CREATE INDEX ON street_index (city_code, street_norm)")
    op.execute("ALTER TABLE usage_daily ADD COLUMN suggestions_paid INT NOT NULL DEFAULT 0")


def downgrade() -> None:
    op.execute("ALTER TABLE usage_daily DROP COLUMN suggestions_paid")
    op.execute("DROP MATERIALIZED VIEW street_index")
