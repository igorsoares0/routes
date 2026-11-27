"""Exceções de domínio. Convertidas em HTTP num só lugar (app/main.py).

A API devolve códigos; os textos para o usuário são traduzidos no app.
"""


class DomainError(Exception):
    status_code = 400
    code = "error"

    def __init__(self, message: str = "", **details: object) -> None:
        super().__init__(message or self.code)
        self.message = message or self.code
        self.details = details


class ValidationFailed(DomainError):
    status_code = 422
    code = "validation_failed"


class TooManyStops(DomainError):
    status_code = 422
    code = "too_many_stops"


class NoStopsResolved(DomainError):
    status_code = 422
    code = "no_stops_resolved"


class GeocoderUnavailable(DomainError):
    status_code = 503
    code = "geocoder_unavailable"


class GeocoderBudgetExceeded(DomainError):
    status_code = 429
    code = "geocoder_budget_exceeded"


class BillingUnavailable(DomainError):
    status_code = 503
    code = "billing_unavailable"


class WebhookUnauthorized(DomainError):
    status_code = 401
    code = "invalid_webhook_auth"


class RoutingUnavailable(DomainError):
    status_code = 503
    code = "routing_unavailable"


# --- Catálogo de erros da API (doc §14) ---


class ValidationError(DomainError):
    status_code = 400
    code = "validation_error"


class Forbidden(DomainError):
    status_code = 403
    code = "forbidden"


class NotFound(DomainError):
    status_code = 404
    code = "not_found"


class PlanLimitStops(DomainError):
    status_code = 402
    code = "plan_limit_stops"


class PlanLimitOptimizations(DomainError):
    status_code = 402
    code = "plan_limit_optimizations"


class RouteBusy(DomainError):
    status_code = 409
    code = "route_busy"


class InvalidState(DomainError):
    status_code = 409
    code = "invalid_state"


class RouteTooLarge(DomainError):
    status_code = 413
    code = "route_too_large"


class NoGeocodedStops(DomainError):
    status_code = 422
    code = "no_geocoded_stops"
