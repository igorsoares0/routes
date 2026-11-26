import pytest

from app.geocoding.normalize import normalize
from app.geocoding.providers.here import parse_here_response
from app.geocoding.service import GeoContext, ReviewPolicy, review_reasons
from app.geocoding.types import GeocodeResult
from app.optimization.jobs import _original_distance
from app.optimization.valhalla import UNREACHABLE, Matrix, parse_matrix
from app.optimization.vroom import build_problem, parse_solution

CITY = "São Leopoldo, RS"


@pytest.mark.parametrize(
    ("raw", "query", "complement"),
    [
        ("1) Av Independência 1234 ap 302", "Av Independência 1234, São Leopoldo, RS", "ap 302"),
        (
            "R. Independência, 1234 ap 302, São Leopoldo",
            "R. Independência, 1234, São Leopoldo",
            "ap 302",
        ),
        (
            "av. dom joão becker, 500 - cj 110",
            "av. dom joão becker, 500, São Leopoldo, RS",
            "cj 110",
        ),
        ("Rua São Joaquim 900", "Rua São Joaquim 900, São Leopoldo, RS", None),
        (
            "Rua Bento Gonçalves 100, Novo Hamburgo - RS",
            "Rua Bento Gonçalves 100, Novo Hamburgo - RS",
            None,
        ),
        ("Rua Lindolfo Collor 300 93010-000", "Rua Lindolfo Collor 300 93010-000", None),
        (
            "  Rua  Marquês do Herval   200  casa 2 ",
            "Rua Marquês do Herval 200, São Leopoldo, RS",
            "casa 2",
        ),
        ("Rua sao leopoldo 10", "Rua sao leopoldo 10", None),  # tem o nome da cidade: não repete
    ],
)
def test_normalize(raw: str, query: str, complement: str | None) -> None:
    n = normalize(raw, CITY)
    assert n.query == query
    assert n.complement == complement


def test_parse_here_prefers_access_point() -> None:
    data = {
        "items": [
            {
                "title": "Rua Independência 1234, Centro, São Leopoldo - RS, 93010-001, Brasil",
                "resultType": "houseNumber",
                "position": {"lat": -29.76, "lng": -51.14},
                "access": [{"lat": -29.7601, "lng": -51.1402}],
                "address": {
                    "street": "Rua Independência",
                    "houseNumber": "1234",
                    "district": "Centro",
                },
                "scoring": {"queryScore": 0.97},
            }
        ]
    }
    r = parse_here_response(data)
    assert r is not None
    assert (r.lon, r.lat) == (-51.1402, -29.7601)
    assert r.label == "Rua Independência, 1234"
    assert r.district == "Centro"
    assert r.confidence == 0.97


def test_parse_here_empty() -> None:
    assert parse_here_response({"items": []}) is None


POLICY = ReviewPolicy(min_confidence=0.7, max_distance_m=40_000)
CTX = GeoContext("São Leopoldo, RS", -51.1477, -29.7604)


def _result(**kw: object) -> GeocodeResult:
    base = dict(
        lon=-51.15,
        lat=-29.77,
        label="x",
        district=None,
        confidence=0.95,
        source="here",
        result_type="houseNumber",
    )
    return GeocodeResult(**{**base, **kw})  # type: ignore[arg-type]


def test_review_reasons() -> None:
    assert review_reasons(_result(), POLICY, CTX) == ()
    assert review_reasons(None, POLICY, CTX) == ("not_found",)
    assert review_reasons(_result(confidence=0.5), POLICY, CTX) == ("low_confidence",)
    assert review_reasons(_result(result_type="street"), POLICY, CTX) == ("no_house_number",)
    # São Paulo: longe demais
    assert "far_from_city" in review_reasons(_result(lon=-46.63, lat=-23.55), POLICY, CTX)


def test_parse_matrix_handles_unreachable() -> None:
    data = {
        "sources_to_targets": [
            [
                {"from_index": 0, "to_index": 0, "time": 0, "distance": 0},
                {"from_index": 0, "to_index": 1, "time": 600.4, "distance": 5.1234},
            ],
            [
                {"from_index": 1, "to_index": 0, "time": None, "distance": None},
                {"from_index": 1, "to_index": 1, "time": 0, "distance": 0},
            ],
        ]
    }
    m = parse_matrix(data, 2)
    assert m.durations == [[0, 600], [UNREACHABLE, 0]]
    assert m.distances == [[0, 5123], [UNREACHABLE, 0]]


def test_vroom_problem_and_solution() -> None:
    m = Matrix(durations=[[0, 1], [1, 0]], distances=[[0, 1], [1, 0]])
    body = build_problem(m, [1], [120], round_trip=False)
    assert "end_index" not in body["vehicles"][0]
    assert body["jobs"] == [{"id": 1, "location_index": 1, "service": 120}]

    sol = parse_solution(
        {
            "code": 0,
            "routes": [
                {
                    "steps": [
                        {"type": "start", "arrival": 0},
                        {"type": "job", "id": 2, "arrival": 300},
                        {"type": "job", "id": 1, "arrival": 900},
                        {"type": "end", "arrival": 1500},
                    ]
                }
            ],
            "unassigned": [{"id": 3}],
        }
    )
    assert [j.location_index for j in sol.jobs] == [2, 1]
    assert sol.end_arrival_s == 1500
    assert sol.unassigned == [3]


def test_original_distance() -> None:
    m = Matrix(durations=[], distances=[[0, 10, 20], [11, 0, 5], [21, 6, 0]])
    assert _original_distance(m, 2, end_index=None) == 10 + 5
    assert _original_distance(m, 2, end_index=0) == 10 + 5 + 21


def test_cache_key_merges_spellings() -> None:
    from app.geocoding.normalize import cache_key

    a = normalize("1) Rua Independência 1234 ap 302", CITY).query
    b = normalize("11) Rua Independência, 1234 apto 101", CITY).query
    c = normalize("R. independencia 1234", CITY).query
    assert cache_key(a) == cache_key(b) == cache_key(c)
    assert cache_key("Av. Unisinos, 950") == "avenida unisinos 950"
    assert cache_key(cache_key(a)) == cache_key(a)


def test_city_name_is_not_taken_as_district() -> None:
    from app.geocoding.service import district_mismatch

    r = _result(district="Centro")
    assert not district_mismatch("Rua das Flores 100, São Leopoldo, RS", r, "São Leopoldo")
    assert district_mismatch("Rua Dois 160, Jardim A, São Leopoldo, RS", r, "São Leopoldo")
