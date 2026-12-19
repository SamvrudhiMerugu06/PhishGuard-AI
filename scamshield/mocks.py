"""Deterministic stand-ins for external services, used by tests and the demo."""
from __future__ import annotations

import json
import re
import time

from .intel import ThreatIntelSource
from .llm import LLMClient
from .models import ThreatReport


class MockIntelSource(ThreatIntelSource):
    """Flags `malicious` domains. `failures` is a list of exceptions raised on successive calls."""

    def __init__(self, name="mock_intel", malicious=(), failures=(), always_fail: Exception | None = None):
        self.name = name
        self.malicious = {d.lower() for d in malicious}
        self.failures = list(failures)
        self.always_fail = always_fail
        self.calls = 0

    def check(self, indicators):
        self.calls += 1
        if self.always_fail:
            raise self.always_fail
        if self.failures:
            raise self.failures.pop(0)
        return [ThreatReport(i, i in self.malicious, self.name, 1.0 if i in self.malicious else 0.0)
                for i in indicators]


_KEYWORDS = [
    r"kyc", r"blocked", r"suspended", r"\botp\b", r"upi pin", r"refund", r"\bfee\b", r"deposit",
    r"urgent", r"immediately", r"click", r"work from home", r"\bearn", r"lottery", r"lucky draw",
    r"\bwon\b", r"prize", r"customs", r"disconnect", r"telegram", r"whatsapp", r"penalty",
    r"collect request", r"accidentally", r"could not be delivered", r"deactivated", r"claim",
]
_NEGATION = re.compile(r"\b(do not|don't|never)\b[^.]{0,25}\b(share|disclose)\b", re.I)


class MockLLM(LLMClient):
    """Keyword-based fake model that returns JSON text, like a real one would.

    failures: list of items consumed per call - an Exception is raised, a str is returned as the raw reply.
    delay: seconds to sleep before answering (to simulate a slow model).
    """

    def __init__(self, failures=(), delay: float = 0.0, always_raw: str | None = None):
        self.failures = list(failures)
        self.delay = delay
        self.always_raw = always_raw
        self.calls = 0

    def complete(self, prompt: str) -> str:
        self.calls += 1
        if self.delay:
            time.sleep(self.delay)
        if self.failures:
            item = self.failures.pop(0)
            if isinstance(item, Exception):
                raise item
            return item
        if self.always_raw is not None:
            return self.always_raw
        m = re.search(r"<message>((?:(?!<message>).)*)</message>\s*$", prompt, re.S)
        msg = m.group(1) if m else prompt
        hits = sum(1 for k in _KEYWORDS if re.search(k, msg, re.I))
        if _NEGATION.search(msg):
            hits = max(0, hits - 2)
        if hits >= 3:
            out = {"verdict": "SCAM", "confidence": 0.9, "reasons": ["Multiple scam indicators"]}
        elif hits >= 1:
            out = {"verdict": "SUSPICIOUS", "confidence": 0.6, "reasons": ["Some scam indicators"]}
        else:
            out = {"verdict": "SAFE", "confidence": 0.85, "reasons": ["No scam indicators"]}
        return json.dumps(out)
