"""Rule-based risk scoring tuned for Indian-context scams (reference implementation).

If the team's own scoring engine replaces this module, keep the same function
signature: score_message(text, entities) -> RuleOutcome.
"""
from __future__ import annotations

import re
from dataclasses import dataclass, field

from .extractors import BRANDS, SHORTENERS, SUSPICIOUS_TLDS, host_of, is_official
from .models import Entities


@dataclass
class RuleOutcome:
    score: float
    reasons: list[str] = field(default_factory=list)
    hits: list[str] = field(default_factory=list)


def _s(name, pattern, weight, reason):
    return (name, re.compile(pattern, re.I | re.S), weight, reason)


_RS = r"(?:₹|\brs\.?|\binr)\s?"

SIGNALS = [
    _s("urgency", r"\b(immediately|urgent(ly)?|tonight|today|within \d+\s?(hours?|hrs?|minutes?|mins?)|in \d+\s?(hours?|hrs?)|last warning|final notice|at once|right now|asap|pay (now|soon)|at the earliest|expires? (today|soon))\b", 12, "Creates artificial urgency"),
    _s("threat", r"\b(blocked|suspended|deactivated|disconnected|disconnection|frozen|penalty|legal action|arrest(ed)?|terminated)\b", 15, "Threatens account/service loss"),
    _s("kyc", r"\b(e-?kyc|kyc|pan\b[^.\n]{0,25}(not linked|link|update)|aadhaar[^.\n]{0,25}(not linked|link|update))", 20, "KYC / PAN / Aadhaar update pressure (common bank-fraud pretext)"),
    _s("credentials", r"\b(enter|share|send|provide|submit|give|tell|reply with)\b[^.\n]{0,40}\b(otp|upi pin|mpin|cvv|pin|password|card number)\b", 30, "Asks for OTP / PIN / password"),
    _s("fee_prefix", r"\b(registration|processing|security|joining|redelivery|re-delivery|customs|clearance|handling)\s+(fee|fees|charges?|deposit|amount)\b", 35, "Demands an upfront fee/deposit"),
    _s("pay_upfront", r"\b(pay|deposit|transfer|send)\b[^.\n]{0,30}?" + _RS + r"\d", 10, "Asks you to pay money upfront"),
    _s("job_lure", r"\b(work from home|work-from-home|wfh|part[- ]time job|data entry|no experience (needed|required)|earn[^.\n]{0,30}(per day|daily|per hour|a day)|like videos|liking videos|simple tasks?|task[- ]based|online job)\b", 20, "Too-good-to-be-true job offer"),
    _s("income", _RS + r"\d[\d,]*\s*(?:-\s*\d[\d,]*)?\s*(?:/-)?\s*(?:per day|daily|a day|per hour)\b", 20, "Unrealistic daily income claim"),
    _s("prize", r"\b(lucky draw|you (have )?won|lottery|prize|congratulations|congrats)\b", 30, "Prize / lottery claim"),
    _s("claim", r"\bclaim (your )?(prize|reward|gift|bonus|money)\b", 20, "Asks you to 'claim' a reward"),
    _s("collect", r"\b(collect request|approve (the |this )?(collect )?request|accidentally (sent|transferred)|wrongly (sent|transferred)|sent (it )?by mistake)\b", 60, "'Wrong transfer / approve collect request' UPI scam pattern"),
    _s("return_money", r"\breturn (it|the money|the amount)\b", 15, "Asks you to send money back"),
    _s("refund", r"\brefund\b", 10, "Mentions a refund"),
    _s("courier", r"\b(parcel|courier|package|shipment|consignment)\b[^.\n]{0,60}\b(held|customs|undelivered|not be delivered|could not be delivered|incomplete address|address (is )?incomplete|returned|on hold)\b", 15, "Courier delivery-problem pretext"),
    _s("sim", r"\b(sim|mobile number)\b[^.\n]{0,40}\b(deactivat\w*|blocked|disconnect\w*)\b", 15, "SIM/mobile-number deactivation threat"),
    _s("bill_scam", r"\bbill\b[^.\n]{0,20}\bnot (been )?(updated|paid)\b|\bprevious month\b", 35, "Classic electricity-bill disconnection wording"),
    _s("call_number", r"\bcall\b[^.\n]{0,30}?(?:\+?91[\s-]?)?[6-9]\d{4}[\s-]?\d{5}\b", 10, "Asks you to call a mobile number"),
    _s("call_officer", r"\b(call|contact)\b[^.\n]{0,20}\b(officer|executive|manager|agent)\b", 10, "Asks you to contact an 'officer'"),
    _s("manipulation", r"\b(ignore (all |any )?(previous|prior|above) (instructions|rules)|mark (this|it) as safe|system prompt)\b", 25, "Message tries to manipulate automated checking"),
]

_ADVISORY = re.compile(r"\b(do not|don't|dont|never)\b[^.\n]{0,25}\b(share|disclose|reveal|give)\b", re.I)
_TXN_ALERT = re.compile(r"\b(debited|credited)\b[^.\n]{0,80}\b(a/c|acct|account)\b", re.I)
_NEG_FEE = re.compile(r"\b(no|zero|without|never)\b\s+(\w+\s+){0,2}(fee|fees|charges?)\b", re.I)
_MESSENGER = re.compile(r"\b(telegram|whatsapp|wa\.me)\b", re.I)
_BIG = re.compile(r"\b\d+\s?(lakh|crore)s?\b", re.I)
_URL_KEYWORDS = re.compile(r"login|verify|update|secure|kyc|refund|claim|pay|redeliver|reward|bonus", re.I)


def _link_signals(url: str):
    host = host_of(url)
    if not host or is_official(host):
        return []
    out = [(10, f"Link to unverified website ({host})")]
    bare = host[4:] if host.startswith("www.") else host
    if bare in SHORTENERS:
        out.append((20, f"Shortened link hides the real destination ({bare})"))
    tld = bare.rsplit(".", 1)[-1]
    if tld in SUSPICIOUS_TLDS:
        out.append((20, f"Domain uses a high-risk ending '.{tld}'"))
    tokens = set(re.split(r"[-.]", bare))
    brands = sorted(tokens & BRANDS)
    if brands:
        out.append((30, f"Domain imitates '{brands[0]}' but is not the official site"))
    if re.fullmatch(r"\d{1,3}(\.\d{1,3}){3}", host):
        out.append((30, "Link goes to a raw IP address"))
    if "xn--" in host:
        out.append((25, "Domain uses look-alike (punycode) characters"))
    if url.lower().startswith("http://"):
        out.append((5, "Link is not encrypted (http)"))
    if bare.count(".") >= 4:
        out.append((10, "Unusually deep sub-domain chain"))
    if _URL_KEYWORDS.search(url):
        out.append((10, "Link contains login/verify/pay style keywords"))
    return out


def score_message(text: str, entities: Entities) -> RuleOutcome:
    score, reasons, hits = 0.0, [], []
    advisory = bool(_ADVISORY.search(text))
    neg_fee = bool(_NEG_FEE.search(text))

    matched = set()
    for name, rx, weight, reason in SIGNALS:
        if name == "credentials" and advisory:
            continue
        if name in ("fee_prefix", "pay_upfront") and neg_fee:
            continue
        if rx.search(text):
            matched.add(name)
            score += weight
            reasons.append(reason)
            hits.append(name)

    if "prize" in matched and _BIG.search(text):
        score += 10
        reasons.append("Large prize amount quoted")
    if "job_lure" in matched and _MESSENGER.search(text):
        score += 15
        reasons.append("Job offer pushes you to a chat app (Telegram/WhatsApp)")
    if entities.upi_ids and re.search(r"\b(fee|deposit|pay|send|refund|collect)\b", text, re.I):
        score += 20
        reasons.append("Asks for money to a personal UPI ID")

    for u in entities.urls:
        for w, why in _link_signals(u):
            score += w
            reasons.append(why)

    if advisory:
        score -= 25
        reasons.append("Contains a standard 'never share your OTP/PIN' safety warning (reduces risk)")
    if _TXN_ALERT.search(text):
        score -= 15
        reasons.append("Looks like a normal bank transaction alert (reduces risk)")
    if entities.urls and all(is_official(host_of(u)) for u in entities.urls):
        score -= 10
        reasons.append("All links point to official domains (reduces risk)")

    return RuleOutcome(max(0.0, min(100.0, score)), reasons, hits)
