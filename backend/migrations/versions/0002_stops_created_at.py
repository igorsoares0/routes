"""stops.created_at: ordem em que as paradas foram adicionadas.

Diferença em relação ao doc §11 (anotar em ADR): sem ela, paradas ainda não otimizadas
não têm ordem estável na lista. clock_timestamp() diferencia linhas do mesmo INSERT.

Revision ID: 0002
Revises: 0001
Create Date: 2026-11-25
"""

from alembic import op

revision = "0002"
down_revision = "0001"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        "ALTER TABLE stops ADD COLUMN created_at TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp()"
    )
    op.execute("CREATE INDEX ON stops (route_id, created_at)")


def downgrade() -> None:
    op.execute("ALTER TABLE stops DROP COLUMN created_at")
