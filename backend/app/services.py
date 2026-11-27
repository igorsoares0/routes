"""Monta os serviços compartilhados pela API e pelo worker (um conjunto por processo)."""

from dataclasses import dataclass

import httpx

from app.config import Settings
from app.db import sessionmaker
from app.geocoding.budget import PgCallBudget
from app.geocoding.cache import PgGeocodeCache
from app.geocoding.local_cnefe import CnefeGeocoder
from app.geocoding.providers.here import HereGeocoder
from app.geocoding.providers.here_suggest import HereSuggester
from app.geocoding.service import GeocodingService, ReviewPolicy
from app.geocoding.suggest import SuggestService
from app.geocoding.types import Geocoder, Suggester
from app.infra.revenuecat import RevenueCatClient
from app.infra.storage import PhotoStorage
from app.optimization.valhalla import ValhallaClient
from app.optimization.vroom import VroomClient


@dataclass
class Services:
    settings: Settings
    geocoding: GeocodingService
    budget: PgCallBudget
    suggest: SuggestService
    valhalla: ValhallaClient
    vroom: VroomClient
    storage: PhotoStorage
    revenuecat: RevenueCatClient


def build_services(
    cfg: Settings,
    client: httpx.AsyncClient,
    paid_geocoder: Geocoder | None = None,
    paid_suggester: Suggester | None = None,
    storage: PhotoStorage | None = None,
    revenuecat: RevenueCatClient | None = None,
) -> Services:
    sm = sessionmaker()
    budget = PgCallBudget(sm, cfg.here_max_calls_per_day)
    geocoding = GeocodingService(
        geocoder=paid_geocoder or HereGeocoder(client, cfg.here_api_key, cfg.here_geocode_url),
        cache=PgGeocodeCache(sm),
        budget=budget,
        policy=ReviewPolicy(cfg.review_confidence, cfg.max_distance_from_city_m),
        max_concurrency=cfg.here_max_concurrency,
        local=CnefeGeocoder(sm),
    )
    suggest = SuggestService(
        sm,
        CnefeGeocoder(sm),
        paid_suggester or HereSuggester(client, cfg.here_api_key, cfg.here_autosuggest_url),
        budget,
        cfg,
    )
    return Services(
        settings=cfg,
        geocoding=geocoding,
        budget=budget,
        suggest=suggest,
        valhalla=ValhallaClient(client, cfg.valhalla_url),
        vroom=VroomClient(client, cfg.vroom_url),
        storage=storage or PhotoStorage(cfg),
        revenuecat=revenuecat
        or RevenueCatClient(
            client, cfg.revenuecat_api_key, cfg.revenuecat_api_url, cfg.revenuecat_entitlement
        ),
    )
