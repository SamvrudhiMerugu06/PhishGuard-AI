from __future__ import annotations

import uuid
from dataclasses import dataclass, field
from enum import Enum


class Verdict(str, Enum):
    SAFE = "SAFE"
    SUSPICIOUS = "SUSPICIOUS"
    SCAM = "SCAM"

    @property
    def level(self) -> int:
        return {"SAFE": 0, "SUSPICIOUS": 1, "SCAM": 2}[self.value]


@dataclass
class Entities:
    urls: list[str] = field(default_factory=list)
    domains: list[str] = field(default_factory=list)
    phones: list[str] = field(default_factory=list)
    upi_ids: list[str] = field(default_factory=list)
    emails: list[str] = field(default_factory=list)
    amounts: list[float] = field(default_factory=list)

    def to_dict(self) -> dict:
        return {k: list(v) for k, v in self.__dict__.items()}


@dataclass
class ThreatReport:
    indicator: str
    malicious: bool
    source: str = ""
    score: float = 0.0  # 0..1
    details: str = ""
    authoritative: bool = False  # e.g. our own blocklist: a hit can't be "contradicted" by silence elsewhere


@dataclass
class IntelResult:
    reports: list[ThreatReport] = field(default_factory=list)
    sources_ok: list[str] = field(default_factory=list)
    sources_failed: dict[str, str] = field(default_factory=dict)

    @property
    def all_failed(self) -> bool:
        return bool(self.sources_failed) and not self.sources_ok

    def malicious_indicators(self) -> dict[str, list[str]]:
        out: dict[str, list[str]] = {}
        for r in self.reports:
            if r.malicious:
                out.setdefault(r.indicator, []).append(r.source)
        return out

    def disagreements(self) -> set[str]:
        """Indicators that one source calls malicious and another calls clean."""
        auth = {r.indicator for r in self.reports if r.malicious and r.authoritative}
        flags: dict[str, set[bool]] = {}
        for r in self.reports:
            flags.setdefault(r.indicator, set()).add(r.malicious)
        return {k for k, v in flags.items() if len(v) == 2 and k not in auth}


@dataclass
class LLMOpinion:
    label: Verdict
    confidence: float
    reasons: list[str] = field(default_factory=list)


@dataclass
class AnalysisResult:
    verdict: Verdict
    score: float
    confidence: float
    reasons: list[str]
    entities: Entities
    sources_ok: list[str] = field(default_factory=list)
    sources_failed: dict[str, str] = field(default_factory=dict)
    llm_used: bool = False
    needs_review: bool = False
    review_reasons: list[str] = field(default_factory=list)
    degraded: bool = False
    warnings: list[str] = field(default_factory=list)
    message_id: str = field(default_factory=lambda: uuid.uuid4().hex[:12])

    def to_dict(self) -> dict:
        return {
            "message_id": self.message_id,
            "verdict": self.verdict.value,
            "score": self.score,
            "confidence": self.confidence,
            "reasons": list(self.reasons),
            "entities": self.entities.to_dict(),
            "sources_ok": list(self.sources_ok),
            "sources_failed": dict(self.sources_failed),
            "llm_used": self.llm_used,
            "needs_review": self.needs_review,
            "review_reasons": list(self.review_reasons),
            "degraded": self.degraded,
            "warnings": list(self.warnings),
        }
