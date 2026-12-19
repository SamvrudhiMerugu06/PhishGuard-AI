"""Entity extraction: URLs, domains, Indian mobile numbers, UPI IDs, emails, amounts."""
from __future__ import annotations

import re
from urllib.parse import urlsplit

from .models import Entities

_TLDS = (
    "com|in|net|org|xyz|top|info|link|site|online|club|ly|me|co|app|click|live|shop|vip|"
    "buzz|icu|store|sbi|ws|cc|tk|ml|ga|cf|gq|page|cyou|work|support|help|cloud"
)

EMAIL_RE = re.compile(r"(?<![\w.\-])[\w.+\-]+@[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)+")
UPI_RE = re.compile(r"(?<![\w.\-@])([A-Za-z0-9][\w.\-]{1,255})@([A-Za-z][A-Za-z0-9]{1,30})(?!\.?[A-Za-z0-9@])")
URL_RE = re.compile(
    r"(?:(?:https?://|www\.)[^\s<>\"'()\[\]]+)"
    r"|(?:\b(?:[a-z0-9](?:[a-z0-9\-]{0,61}[a-z0-9])?\.)+(?:%s)\b(?:/[^\s<>\"'()\[\]]*)?)" % _TLDS,
    re.I,
)
PHONE_RE = re.compile(r"(?<!\d)(?:\+?91[\s-]?)?([6-9]\d{4}[\s-]?\d{5})(?!\d)")
AMOUNT_RE = re.compile(
    r"(?:₹|\brs\.?|\binr)\s?(\d[\d,]*(?:\.\d+)?)|\b(\d[\d,]*(?:\.\d+)?)\s?rupees\b", re.I
)

OFFICIAL_DOMAINS = {
    "amazon.in", "amazon.com", "flipkart.com", "sbi.co.in", "onlinesbi.sbi", "onlinesbi.com",
    "hdfcbank.com", "icicibank.com", "axisbank.com", "kotak.com", "paytm.com", "phonepe.com",
    "irctc.co.in", "indiapost.gov.in", "npci.org.in", "uidai.gov.in", "incometax.gov.in",
    "zerodha.com", "naukri.com", "jio.com", "airtel.in",
}
OFFICIAL_SUFFIXES = (".gov.in", ".nic.in")
BRANDS = {
    "sbi", "hdfc", "icici", "axis", "kotak", "paytm", "phonepe", "gpay", "amazon", "flipkart",
    "indiapost", "bescom", "tsspdcl", "tneb", "jio", "airtel", "irctc", "npci", "aadhaar",
    "uidai", "incometax",
}
SHORTENERS = {"bit.ly", "tinyurl.com", "t.co", "goo.gl", "cutt.ly", "rb.gy", "is.gd", "shorturl.at",
              "tiny.cc", "ow.ly", "rebrand.ly"}
SUSPICIOUS_TLDS = {"xyz", "top", "click", "online", "site", "link", "vip", "shop", "live", "info",
                   "club", "buzz", "icu", "cyou", "tk", "ml", "ga", "cf", "gq", "work"}


def _dedupe(seq):
    seen, out = set(), []
    for x in seq:
        if x not in seen:
            seen.add(x)
            out.append(x)
    return out


def host_of(url: str) -> str:
    u = url if re.match(r"^[a-z][a-z0-9+.\-]*://", url, re.I) else "http://" + url
    try:
        host = (urlsplit(u).hostname or "").lower().rstrip(".")
    except ValueError:
        return ""
    return host


def is_official(host: str) -> bool:
    host = host.lower()
    if host in ("gov.in", "nic.in") or host.endswith(OFFICIAL_SUFFIXES):
        return True
    return any(host == d or host.endswith("." + d) for d in OFFICIAL_DOMAINS)


def extract_entities(text: str) -> Entities:
    emails = EMAIL_RE.findall(text)
    masked = EMAIL_RE.sub(" ", text)
    upis = [m.group(0) for m in UPI_RE.finditer(masked)]
    masked = UPI_RE.sub(" ", masked)

    urls = []
    for m in URL_RE.finditer(masked):
        u = m.group(0).rstrip(".,;:!?'\")")
        if u:
            urls.append(u)
    domains = []
    for u in urls:
        h = host_of(u)
        if h:
            domains.append(h[4:] if h.startswith("www.") else h)

    phones = []
    for m in PHONE_RE.finditer(masked):
        phones.append(re.sub(r"[\s-]", "", m.group(1)))

    amounts = []
    for m in AMOUNT_RE.finditer(text):
        raw = (m.group(1) or m.group(2)).replace(",", "").rstrip(".")
        try:
            amounts.append(float(raw))
        except ValueError:
            pass

    return Entities(
        urls=_dedupe(urls), domains=_dedupe(domains), phones=_dedupe(phones),
        upi_ids=_dedupe(upis), emails=_dedupe(emails), amounts=_dedupe(amounts),
    )
