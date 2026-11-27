"""Observação do comprovante em coluna própria (ADR-022).

`stops.notes` é o recado do cliente ("Interfone 52"), digitado ao montar a rota. A observação
do motorista ao concluir ("Deixei com o porteiro") não pode apagar esse recado.

Revision ID: 0006
Revises: 0005
Create Date: 2026-11-26
"""

from alembic import op

revision = "0006"
down_revision = "0005"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("ALTER TABLE stops ADD COLUMN proof_note TEXT")


def downgrade() -> None:
    op.execute("ALTER TABLE stops DROP COLUMN proof_note")
