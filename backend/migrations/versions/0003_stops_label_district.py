"""stops.geocode_label e stops.district: endereço como foi encontrado e bairro.

Diferença em relação ao doc §11 (ADR-020 a registrar): a lista mostra "Rua X, 123 · Bairro",
como nos mockups, sem consultar a geocodificação de novo; o bairro ajuda o motorista a perceber
pino em lugar errado.

Revision ID: 0003
Revises: 0002
Create Date: 2026-11-25
"""

from alembic import op

revision = "0003"
down_revision = "0002"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("ALTER TABLE stops ADD COLUMN geocode_label TEXT, ADD COLUMN district TEXT")


def downgrade() -> None:
    op.execute("ALTER TABLE stops DROP COLUMN geocode_label, DROP COLUMN district")
