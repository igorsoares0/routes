"""Estado da assinatura no RevenueCat (doc §17).

A cada aviso (webhook), o servidor consulta o assinante na API do RevenueCat em vez de confiar
só no aviso — é o que o RevenueCat recomenda, e resolve avisos fora de ordem ou repetidos.
A regra de ouro: vale o entitlement `pro`, nunca o produto.
"""

from dataclasses import dataclass
from datetime import UTC, datetime
from typing import Protocol

import httpx

from app.core.errors import BillingUnavailable

LIFETIME = datetime(2100, 1, 1, tzinfo=UTC)  # entitlement sem data de fim


@dataclass(frozen=True)
class ProState:
    pro_until: datetime | None  # None = nunca teve o Pro
    status: str | None  # active | in_trial | billing_issue | expired


class ProSource(Protocol):
    async def pro_state(self, app_user_id: str) -> ProState: ...


class RevenueCatClient:
    def __init__(self, client: httpx.AsyncClient, api_key: str, url: str, entitlement: str):
        self._client, self._key, self._url, self._ent = client, api_key, url, entitlement

    @property
    def enabled(self) -> bool:
        return bool(self._key)

    async def pro_state(self, app_user_id: str) -> ProState:
        try:
            resp = await self._client.get(
                f"{self._url}/subscribers/{app_user_id}",
                headers={"Authorization": f"Bearer {self._key}"},
                timeout=15,
            )
        except httpx.HTTPError as exc:
            raise BillingUnavailable("revenuecat unreachable") from exc
        if resp.status_code >= 400:
            raise BillingUnavailable(f"revenuecat {resp.status_code}")
        return parse_subscriber(resp.json(), self._ent)


def _date(v: str | None) -> datetime | None:
    return datetime.fromisoformat(v.replace("Z", "+00:00")) if v else None


def parse_subscriber(data: dict, entitlement: str, now: datetime | None = None) -> ProState:
    """GET /v1/subscribers/{id} → até quando é Pro e em que situação."""
    sub = data.get("subscriber") or {}
    ent = (sub.get("entitlements") or {}).get(entitlement)
    if ent is None:
        return ProState(None, None)
    ends = [d for d in (_date(ent.get("expires_date")), _date(ent.get("grace_period_expires_date")))
            if d]  # fmt: skip
    until = max(ends) if ends else LIFETIME
    if ent.get("expires_date") is None:
        until = LIFETIME

    product = ent.get("product_identifier") or ""
    subs = sub.get("subscriptions") or {}
    # Google Play: o entitlement pode vir "produto:plano"; a chave das assinaturas, só "produto"
    detail = subs.get(product) or subs.get(product.split(":")[0]) or {}

    if until <= (now or datetime.now(UTC)):
        status = "expired"
    elif detail.get("billing_issues_detected_at"):
        status = "billing_issue"  # pagamento falhou; a loja ainda dá um prazo
    elif (detail.get("period_type") or "").lower() == "trial":
        status = "in_trial"
    else:
        status = "active"
    return ProState(until, status)
