"""Índice espacial no centro das ruas: "em que cidade estou" fica instantâneo.

A busca da cidade mais próxima (contexto da rota e do autocompletar) passa a usar street_index
(44 mil linhas, com índice GiST) em vez de varrer os ~2 milhões de endereços.

Revision ID: 0005
Revises: 0004
Create Date: 2026-11-26
"""

from alembic import op

revision = "0005"
down_revision = "0004"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("CREATE INDEX street_index_center_gist ON street_index USING gist (center)")


def downgrade() -> None:
    op.execute("DROP INDEX street_index_center_gist")
