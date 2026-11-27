from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    # Banco (docker compose: porta 5440 nesta máquina)
    database_url: str = "postgresql+asyncpg://rotas:rotas@localhost:5440/rotas"

    # Autenticação (doc §16). "firebase" = token do app; "dev" = usuário de teste (só testes).
    auth_mode: str = "firebase"
    firebase_project_id: str = ""
    # Chave de serviço (para excluir contas no Firebase). Fora do git: backend/.secrets/
    firebase_credentials_path: str = ".secrets/firebase-admin.json"

    here_api_key: str = ""
    here_geocode_url: str = "https://geocode.search.hereapi.com/v1/geocode"
    here_max_concurrency: int = 5
    # Teto de consultas pagas à HERE por dia, somando todos os usuários.
    here_max_calls_per_day: int = 300
    here_autosuggest_url: str = "https://autosuggest.search.hereapi.com/v1/autosuggest"
    # Autocompletar (RF-11): a HERE só entra com texto deste tamanho e até este limite por
    # usuário e dia. A base local (CNEFE) não tem limite. [calibrar]
    suggest_paid_min_chars: int = 4
    suggest_paid_per_user_day: int = 100

    # Fotos de comprovante (doc §19: URL pré-assinada; R2 em produção, MinIO local)
    storage_endpoint: str = "http://localhost:9010"
    storage_access_key: str = ""
    storage_secret_key: str = ""
    storage_bucket: str = "rotas-proofs"
    storage_region: str = "auto"  # R2 usa "auto"
    photo_url_ttl_s: int = 600  # validade curta (doc §21)

    valhalla_url: str = "http://localhost:8002"
    vroom_url: str = "http://localhost:3000"

    # País e região padrão enquanto não há detecção de país pela partida (country_boundaries).
    default_country: str = "BR"
    default_timezone: str = "America/Sao_Paulo"

    # Cidade padrão enquanto a rota não tem partida (completa endereços sem cidade)
    city_hint: str = "São Leopoldo, RS"
    city_center_lon: float = -51.1477
    city_center_lat: float = -29.7604
    # Resultado mais longe que isso do centro da cidade vai para revisão.
    max_distance_from_city_m: float = 40_000

    # Abaixo disso a parada é marcada para revisão (RF-21). [calibrar]
    review_confidence: float = 0.7
    # Tempo de serviço padrão por parada e acréscimo por pacote extra, em segundos. [calibrar]
    default_service_s: int = 120
    extra_package_service_s: int = 20
    # Assinatura (doc §17): RevenueCat. Vazios = desligado (desenvolvimento sem loja).
    # webhook_auth: valor exato do cabeçalho Authorization configurado no painel do RevenueCat.
    revenuecat_webhook_auth: str = ""
    revenuecat_api_key: str = ""  # chave secreta (sk_...), só no servidor
    revenuecat_api_url: str = "https://api.revenuecat.com/v1"
    revenuecat_entitlement: str = "pro"
    # Só desenvolvimento: compra simulada (POST /v1/billing/fake) para testar o paywall sem loja
    billing_fake: bool = False

    # Planos (doc §17, RF-17, RF-35). Paradas do grátis vêm de country_config (padrão abaixo).
    free_max_stops: int = 15
    free_optimizations_per_day: int = 1
    pro_optimizations_per_day: int = 100  # proteção contra abuso [calibrar]
    max_stops: int = 250
    # Até quantas entradas a API geocodifica na hora; acima disso vira job (doc §14).
    sync_geocode_max_entries: int = 50


@lru_cache
def get_settings() -> Settings:
    return Settings()
