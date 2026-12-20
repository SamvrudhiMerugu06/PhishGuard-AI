"""Threat-intel sources and a fault-tolerant aggregator."""
from __future__ import annotations

import logging
import time
from abc import ABC, abstractmethod

from .config import Config
from .models import IntelResult, ThreatReport
from .resilience import CircuitBreaker, retry

log = logging.getLogger("scamshield.intel")


class ThreatIntelSource(ABC):
    """Adapter interface. Wrap VirusTotal / Google Safe Browsing / PhishTank etc. in this."""

    name: str = "source"
    authoritative: bool = False  # True for sources whose "malicious" verdict is not up for debate

    @abstractmethod
    def check(self, indicators: list[str]) -> list[ThreatReport]:
        ...


class LocalBlocklistSource(ThreatIntelSource):
    """Offline source - always available, so there is always at least one fallback."""

    name = "local_blocklist"
    authoritative = True

    def __init__(self, domains=()):
        self.domains = {d.lower() for d in domains}

    @classmethod
    def from_file(cls, path: str) -> "LocalBlocklistSource":
        with open(path, encoding="utf-8") as f:
            return cls(l.strip() for l in f if l.strip() and not l.startswith("#"))

    def check(self, indicators):
        out = []
        for ind in indicators:
            hit = any(ind == d or ind.endswith("." + d) for d in self.domains)
            out.append(ThreatReport(ind, hit, self.name, 1.0 if hit else 0.0))
        return out


class ThreatIntelAggregator:
    """Query every source; a failing source is skipped, never fatal."""

    def __init__(self, sources, config: Config | None = None, sleep=time.sleep, clock=time.monotonic):
        self.sources = list(sources)
        self.cfg = config or Config()
        self.sleep = sleep
        self.breakers = {
            s.name: CircuitBreaker(self.cfg.breaker_failures, self.cfg.breaker_cooldown_s, clock)
            for s in self.sources
        }

    def lookup(self, indicators: list[str]) -> IntelResult:
        result = IntelResult()
        if not indicators:
            return result
        for src in self.sources:
            br = self.breakers[src.name]
            if not br.allow():
                result.sources_failed[src.name] = "circuit open (recent repeated failures)"
                continue
            try:
                raw = retry(
                    lambda s=src: s.check(list(indicators)),
                    attempts=self.cfg.intel_attempts,
                    base_delay=self.cfg.retry_base_delay_s,
                    max_delay=self.cfg.retry_max_delay_s,
                    max_rate_limit_wait=self.cfg.max_rate_limit_wait_s,
                    sleep=self.sleep,
                )
            except Exception as exc:  # a broken source must never take the pipeline down
                br.record_failure()
                result.sources_failed[src.name] = f"{type(exc).__name__}: {exc}"
                log.warning("threat-intel source %s failed: %s", src.name, exc)
                continue
            br.record_success()
            good = [r for r in (raw or []) if isinstance(r, ThreatReport) and r.indicator in indicators]
            if len(good) != len(raw or []):
                log.warning("source %s returned %d malformed report(s); ignored", src.name, len(raw or []) - len(good))
            result.sources_ok.append(src.name)
            for r in good:
                r.source = r.source or src.name
                r.authoritative = bool(getattr(src, "authoritative", False))
                result.reports.append(r)
        return result
