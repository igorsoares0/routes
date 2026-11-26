"""Separa rua, número, bairro e CEP de um endereço brasileiro em texto livre.

Regras simples por enquanto; a versão final usa libpostal + estas regras (doc §12).
Entrada típica (já normalizada por normalize.py, sem complemento):
    "Rua Independência 1234, São Leopoldo, RS"
    "Avenida 15, 1516, Cidade de Macapa, Macapá - AP"
    "Passagem Bi0nor, 36-B, Araxa, Macapá - AP"
    "Travessa Oito, s/n, Boa Vista, São Leopoldo - RS"
"""

import re
import unicodedata
from dataclasses import dataclass

STREET_TYPES = {
    "rua", "avenida", "travessa", "alameda", "passagem", "passarela", "beco", "estrada",
    "rodovia", "praca", "largo", "ramal", "vila", "via", "viela", "ladeira", "servidao",
    "acesso", "conjunto", "quadra", "travessia",
}  # fmt: skip
ABBREV = {
    "r": "rua", "av": "avenida", "avda": "avenida", "al": "alameda", "tv": "travessa",
    "trav": "travessa", "pc": "praca", "pca": "praca", "estr": "estrada", "rod": "rodovia",
    "psg": "passagem", "pass": "passagem", "bc": "beco", "lg": "largo",
}  # fmt: skip

_CEP = re.compile(r"\b(\d{5})-?(\d{3})\b")
_SN = re.compile(r"^(s\s*/?\s*n|sn|sem numero)$")
_NUM_ONLY = re.compile(r"^(\d{1,5})(?:\s*-?\s*([a-z]))?$")
_NUM_AT_END = re.compile(r"^(?P<street>.*\D)\s+(?P<num>\d{1,5})(?:\s*-?\s*(?P<letter>[a-z]))?$")
_UF = {
    "ac", "al", "ap", "am", "ba", "ce", "df", "es", "go", "ma", "mt", "ms", "mg", "pa",
    "pb", "pr", "pe", "pi", "rj", "rn", "rs", "ro", "rr", "sc", "sp", "se", "to", "brasil",
}  # fmt: skip


def fold(text: str) -> str:
    text = unicodedata.normalize("NFKD", text)
    text = "".join(ch for ch in text if not unicodedata.combining(ch)).lower()
    return " ".join(re.sub(r"[.;:/()]", " ", text).split())


def split_street(street: str) -> tuple[str | None, str]:
    """'r. independencia' → ('rua', 'independencia'). Tipo desconhecido → (None, nome)."""
    tokens = fold(street).split()
    if not tokens:
        return None, ""
    first = ABBREV.get(tokens[0], tokens[0])
    if first in STREET_TYPES and len(tokens) > 1:
        return first, " ".join(tokens[1:])
    return None, " ".join(tokens)


@dataclass(frozen=True)
class ParsedAddress:
    street: str  # como digitado (sem número)
    number: int | None  # None = sem número
    letter: str | None  # 36-B → "b"
    district: str | None  # bairro, se veio
    cep: str | None


def parse(query: str, city: str | None = None) -> ParsedAddress | None:
    cep_match = _CEP.search(query)
    cep = "".join(cep_match.groups()) if cep_match else None
    text = _CEP.sub("", query)
    parts = [p.strip() for p in re.split(r",|\s-\s", text) if p.strip()]
    if not parts:
        return None
    city_f = fold(city) if city else None

    def is_place(p: str) -> bool:
        f = fold(p)
        return f in _UF or (city_f is not None and f == city_f)

    street = parts[0]
    number: int | None = None
    letter: str | None = None
    rest = parts[1:]

    nxt = fold(rest[0]) if rest else ""
    only = _NUM_ONLY.match(nxt)
    if only or (nxt and _SN.match(nxt)):
        # número na parte seguinte: "Avenida 15, 1516" / "Travessa Oito, s/n"
        if only:
            number, letter = int(only.group(1)), only.group(2)
        rest = rest[1:]
    elif m := _NUM_AT_END.match(fold(street)):
        # número no fim da rua: "Rua Independência 1234"
        street, number, letter = m.group("street"), int(m.group("num")), m.group("letter")

    district = next((p for p in rest if not is_place(p)), None)
    return ParsedAddress(street=street.strip(), number=number, letter=letter,
                         district=district, cep=cep)  # fmt: skip
