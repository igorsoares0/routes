"""Normalização mínima (doc §12, passo 1).

A versão completa usa libpostal + regras do Brasil (rules_br.py). Aqui só o
suficiente para endereços colados do WhatsApp: tirar numeração de lista,
separar complemento e garantir a cidade quando ela não foi escrita.
"""

import re
import unicodedata
from dataclasses import dataclass

# "1) ", "2. ", "3 - " no começo da linha
_LIST_NUMBER = re.compile(r"^\s*\d{1,3}\s*[).:\-]\s+")
# Complemento logo depois do número da casa: "1234 ap 302", "1578 - cj 110", "745, bl B"
_COMPLEMENT = re.compile(
    r"(?P<num>\d+)\s*[,\-]?\s*"
    r"(?P<comp>(?:ap|apto|apt|apartamento|cj|conj|conjunto|bl|bloco|casa|sala|sl|lj|loja"
    r"|fundos|frente|cs)\b\.?[^,]*)",
    re.IGNORECASE,
)
_CEP = re.compile(r"\b\d{5}-?\d{3}\b")
_UF = re.compile(r"(?:[,/\-]\s*|\s)(?:rs|sc|pr|sp|rj|mg)\s*$", re.IGNORECASE)
_SPACES = re.compile(r"\s+")


@dataclass(frozen=True)
class NormalizedAddress:
    query: str  # o que vai para o geocodificador
    complement: str | None


def _fold(text: str) -> str:
    text = unicodedata.normalize("NFKD", text)
    return "".join(ch for ch in text if not unicodedata.combining(ch)).lower()


def normalize(raw: str, city_hint: str) -> NormalizedAddress:
    text = _LIST_NUMBER.sub("", raw.strip())
    text = _SPACES.sub(" ", text).strip(" ,;-")

    complement = None
    match = _COMPLEMENT.search(text)
    if match:
        complement = match.group("comp").strip(" ,;-")
        text = text[: match.start()] + match.group("num") + text[match.end() :]
        text = text.strip(" ,;-")

    city = city_hint.split(",")[0].strip()
    has_city = _fold(city) in _fold(text)
    if not has_city and not _CEP.search(text) and not _UF.search(text):
        text = f"{text}, {city_hint}"

    return NormalizedAddress(query=text, complement=complement or None)


_PUNCT = re.compile(r"[.,;:/()\-]+")
_ABBREV = {
    "r": "rua",
    "av": "avenida",
    "avda": "avenida",
    "al": "alameda",
    "tv": "travessa",
    "trav": "travessa",
    "pc": "praca",
    "pca": "praca",
    "estr": "estrada",
    "rod": "rodovia",
}


def cache_key(query: str) -> str:
    """Chave do cache: mesma para formas diferentes de escrever o mesmo endereço.

    "R. Independência, 1234" e "rua independencia 1234" → "rua independencia 1234".
    Evita pagar a HERE duas vezes pela mesma consulta e serve de base para o agrupamento
    (RF-18). Idempotente: cache_key(cache_key(q)) == cache_key(q).
    """
    tokens = _PUNCT.sub(" ", _fold(query)).split()
    return " ".join(_ABBREV.get(t, t) for t in tokens)
