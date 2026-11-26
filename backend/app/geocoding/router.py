from fastapi import APIRouter, Depends, Query

from app.core.auth import current_user
from app.deps import services
from app.models import User
from app.schemas import LonLat, SuggestionOut, SuggestOut
from app.services import Services

router = APIRouter(prefix="/v1/geocode", tags=["geocode"])

HERE_LANG = {"pt-BR": "pt-BR", "en": "en-US", "es": "es-ES"}


@router.get("/suggest", response_model=SuggestOut)
async def suggest(
    q: str = Query(min_length=1, max_length=200),
    lon: float | None = Query(default=None, ge=-180, le=180),
    lat: float | None = Query(default=None, ge=-90, le=90),
    country: str | None = Query(default=None, min_length=2, max_length=2),
    user: User = Depends(current_user),
    svc: Services = Depends(services),
) -> SuggestOut:
    """RF-11. lon/lat: onde a rota acontece (partida, ou a posição do celular)."""
    cfg = svc.settings
    near = (
        (lon, lat)
        if lon is not None and lat is not None
        else (
            cfg.city_center_lon,
            cfg.city_center_lat,
        )
    )
    result = await svc.suggest.suggest(
        user.id,
        q,
        near,
        (country or user.country or cfg.default_country).upper(),
        HERE_LANG.get(user.locale, "en-US"),
    )
    return SuggestOut(
        source=result.source,
        suggestions=[
            SuggestionOut(
                label=s.label,
                district=s.district,
                city=s.city,
                location=LonLat(lon=s.lon, lat=s.lat) if s.lon is not None else None,
                kind=s.kind,
                number_status=s.number_status,
                source=s.source,
                text=s.text,
            )
            for s in result.suggestions
        ],
    )
