"""Input validation (message) and output validation (entities, result)."""
from __future__ import annotations

import math
import re
import unicodedata

from .config import Config
from .errors import InvalidInputError
from .extractors import PHONE_RE, UPI_RE, host_of
from .models import AnalysisResult, Entities, Verdict

_CONTROL = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]")
_ZERO_WIDTH = re.compile(r"[\u200b-\u200d\u2060\ufeff]")
_HOST_RE = re.compile(r"^(?:[a-z0-9](?:[a-z0-9\-]{0,61}[a-z0-9])?\.)+[a-z0-9\-]{2,63}$")
_IP_RE = re.compile(r"^\d{1,3}(?:\.\d{1,3}){3}$")


def validate_message(raw, max_len: int = 5000) -> str:
    """Return a cleaned message or raise InvalidInputError with a specific code."""
    if raw is None:
        raise InvalidInputError("empty_message", "Message is missing.")
    if isinstance(raw, (bytes, bytearray)):
        try:
            raw = bytes(raw).decode("utf-8")
        except UnicodeDecodeError:
            raise InvalidInputError("malformed_encoding", "Message is not valid UTF-8.")
    if not isinstance(raw, str):
        raise InvalidInputError("invalid_type", f"Message must be text, got {type(raw).__name__}.")
    try:
        raw.encode("utf-8")  # lone surrogates etc.
    except UnicodeEncodeError:
        raise InvalidInputError("malformed_encoding", "Message contains invalid characters.")

    text = unicodedata.normalize("NFKC", raw)  # folds full-width look-alikes used to dodge filters
    text = _ZERO_WIDTH.sub("", text)
    text = _CONTROL.sub("", text)
    text = re.sub(r"[ \t]+", " ", text).strip()

    if not text:
        raise InvalidInputError("empty_message", "Message is empty.")
    if not any(ch.isalnum() for ch in text):
        raise InvalidInputError("no_content", "Message has no readable content.")
    if len(text) > max_len:
        raise InvalidInputError("too_long", f"Message exceeds {max_len} characters.")
    return text


def validate_entities(text: str, entities: Entities) -> tuple[Entities, list[str]]:
    """Drop extracted entities that are malformed or not actually present in the text.

    Returns (clean_entities, problems). Never raises: bad entities are removed, not fatal.
    """
    problems: list[str] = []
    low = text.lower()

    urls = []
    for u in entities.urls:
        host = host_of(u)
        if not host or not (_HOST_RE.match(host) or _IP_RE.match(host)):
            problems.append(f"malformed url dropped: {u!r}")
        elif u.lower() not in low:
            problems.append(f"url not found in message dropped: {u!r}")
        else:
            urls.append(u)

    domains = []
    for u in urls:
        h = host_of(u)
        d = h[4:] if h.startswith("www.") else h
        if d not in domains:
            domains.append(d)

    phones = []
    for p in entities.phones:
        if re.fullmatch(r"[6-9]\d{9}", p):
            phones.append(p)
        else:
            problems.append(f"malformed phone dropped: {p!r}")

    upis = []
    for x in entities.upi_ids:
        if UPI_RE.fullmatch(x) and x.lower() in low:
            upis.append(x)
        else:
            problems.append(f"malformed UPI id dropped: {x!r}")

    emails = [e for e in entities.emails if "@" in e and e.lower() in low]
    amounts = [a for a in entities.amounts if isinstance(a, (int, float)) and math.isfinite(a) and a >= 0]

    return Entities(urls, domains, phones, upis, emails, amounts), problems


def validate_result(r: AnalysisResult, cfg: Config | None = None) -> list[str]:
    """Sanity-check an AnalysisResult before it leaves the system. Empty list == valid."""
    cfg = cfg or Config()
    p: list[str] = []
    if not isinstance(r.verdict, Verdict):
        p.append("verdict is not a Verdict")
        return p
    if not isinstance(r.score, (int, float)) or not math.isfinite(r.score) or not 0 <= r.score <= 100:
        p.append(f"score out of range: {r.score!r}")
    else:
        expected = (Verdict.SCAM if r.score >= cfg.scam_threshold
                    else Verdict.SUSPICIOUS if r.score >= cfg.suspicious_threshold else Verdict.SAFE)
        if expected != r.verdict:
            p.append(f"verdict {r.verdict.value} inconsistent with score {r.score}")
    if not isinstance(r.confidence, (int, float)) or not math.isfinite(r.confidence) or not 0 <= r.confidence <= 1:
        p.append(f"confidence out of range: {r.confidence!r}")
    if r.verdict != Verdict.SAFE and not r.reasons:
        p.append("non-SAFE verdict has no reasons")
    if r.needs_review and not r.review_reasons:
        p.append("needs_review is set but review_reasons is empty")
    return p
