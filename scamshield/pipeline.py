"""End-to-end analysis with fallbacks at every external dependency."""
from __future__ import annotations

import logging
import time

from .config import Config
from .errors import InvalidInputError
from .extractors import extract_entities, is_official
from .models import AnalysisResult, Entities, IntelResult, Verdict
from .rules import score_message
from .validation import validate_entities, validate_message, validate_result

log = logging.getLogger("scamshield.pipeline")

LLM_SCORE = {Verdict.SAFE: 10.0, Verdict.SUSPICIOUS: 55.0, Verdict.SCAM: 90.0}


class ScamAnalyzer:
    def __init__(self, intel=None, llm=None, review_queue=None, config: Config | None = None):
        """intel: ThreatIntelAggregator | None, llm: LLMClassifier | None, review_queue: ReviewQueue | None"""
        self.intel = intel
        self.llm = llm
        self.queue = review_queue
        self.cfg = config or Config()

    # ------------------------------------------------------------------ public
    def analyze(self, raw_message) -> AnalysisResult:
        text = validate_message(raw_message, self.cfg.max_message_len)  # raises InvalidInputError
        try:
            result = self._analyze(text)
            problems = validate_result(result, self.cfg)
            if problems:
                log.error("result failed validation: %s", problems)
                result = self._fail_safe(text, "result failed self-check: " + "; ".join(problems))
        except InvalidInputError:
            raise
        except Exception as exc:
            log.exception("unexpected error during analysis")
            result = self._fail_safe(text, f"{type(exc).__name__}")
        self._maybe_enqueue(text, result)
        return result

    # ----------------------------------------------------------------- internals
    def _verdict_for(self, score: float) -> Verdict:
        if score >= self.cfg.scam_threshold:
            return Verdict.SCAM
        if score >= self.cfg.suspicious_threshold:
            return Verdict.SUSPICIOUS
        return Verdict.SAFE

    def _analyze(self, text: str) -> AnalysisResult:
        cfg = self.cfg
        entities, problems = validate_entities(text, extract_entities(text))
        for p in problems:
            log.warning("entity check: %s", p)

        rules = score_message(text, entities)
        reasons = list(rules.reasons)
        warnings: list[str] = []

        # ---- threat intel (optional, may fail) ----
        lookup = [d for d in entities.domains if not is_official(d)]
        intel = IntelResult()
        if self.intel and lookup:
            try:
                intel = self.intel.lookup(lookup)
            except Exception as exc:
                log.exception("threat-intel aggregator crashed")
                intel = IntelResult(sources_failed={"threat_intel": f"{type(exc).__name__}: {exc}"})
        intel_failed_all = bool(lookup) and bool(self.intel) and (intel.all_failed or not (intel.sources_ok or intel.sources_failed))
        if intel.sources_failed:
            if intel.sources_ok:
                warnings.append("Some threat-intel sources were unavailable: " + ", ".join(intel.sources_failed))
            else:
                warnings.append("All threat-intel sources unavailable; verdict relies on message analysis only.")

        flagged = intel.malicious_indicators()
        contested = intel.disagreements()
        uncontested = [d for d in flagged if d not in contested]
        intel_adj = 0.0
        if flagged:
            intel_adj = 40.0 if uncontested else 20.0
            for d, srcs in flagged.items():
                reasons.insert(0, f"Link {d} flagged as malicious by {', '.join(sorted(set(srcs)))}")

        rules_total = min(100.0, rules.score + intel_adj)

        # ---- LLM (optional, may fail) ----
        opinion, llm_failed = None, False
        if self.llm:
            try:
                opinion = self.llm.classify(text, entities)
            except Exception as exc:
                llm_failed = True
                log.warning("LLM unavailable: %s", exc)
                warnings.append(f"AI analysis unavailable ({type(exc).__name__}); verdict relies on rules and threat intel.")

        score = rules_total
        if opinion:
            score = (1 - cfg.llm_weight) * rules_total + cfg.llm_weight * LLM_SCORE[opinion.label]
            reasons.extend(f"AI: {r}" for r in opinion.reasons[:2])
        if uncontested:
            score = max(score, cfg.scam_threshold)  # confirmed-malicious link => SCAM
        score = round(max(0.0, min(100.0, score)), 1)
        verdict = self._verdict_for(score)

        # ---- confidence + human-review triggers ----
        conf, review = 0.9, []
        for name, b in (("SUSPICIOUS", cfg.suspicious_threshold), ("SCAM", cfg.scam_threshold)):
            if abs(score - b) <= cfg.boundary_margin:
                conf -= 0.25
                review.append(f"Score {score} is within {cfg.boundary_margin:g} points of the {name} boundary")
        if opinion and abs(opinion.label.level - self._verdict_for(rules_total).level) >= 2:
            conf -= 0.3
            review.append(f"AI says {opinion.label.value} but rules say {self._verdict_for(rules_total).value}")
        if contested:
            conf -= 0.2
            review.append("Threat-intel sources disagree about: " + ", ".join(sorted(contested)))
        if llm_failed:
            conf -= 0.15
        if intel_failed_all:
            conf -= 0.15
            if verdict == Verdict.SAFE:
                review.append("Links in the message could not be checked (threat-intel outage)")
        if llm_failed and intel_failed_all and verdict != Verdict.SAFE:
            review.append("No external signal available (AI and threat intel both down)")
        conf = round(max(0.1, conf), 2)
        if conf < cfg.review_confidence_threshold:
            review.append(f"Low confidence ({conf})")
        review = list(dict.fromkeys(review))

        seen, uniq = set(), []
        for r in reasons:
            if r not in seen:
                seen.add(r)
                uniq.append(r)
        if verdict == Verdict.SAFE and not uniq:
            uniq = ["No scam indicators found"]

        return AnalysisResult(
            verdict=verdict, score=score, confidence=conf, reasons=uniq[:8], entities=entities,
            sources_ok=intel.sources_ok, sources_failed=intel.sources_failed,
            llm_used=opinion is not None, needs_review=bool(review), review_reasons=review,
            degraded=llm_failed or intel_failed_all, warnings=warnings,
        )

    def _fail_safe(self, text: str, why: str) -> AnalysisResult:
        """When we cannot analyse reliably, never answer SAFE: warn and send to a human."""
        return AnalysisResult(
            verdict=Verdict.SUSPICIOUS, score=50.0, confidence=0.2,
            reasons=["Automatic analysis could not be completed reliably; treat with caution."],
            entities=Entities(), needs_review=True,
            review_reasons=[f"Internal error: {why}"], degraded=True,
            warnings=["Internal error during analysis; routed to human review."],
        )

    def _maybe_enqueue(self, text: str, result: AnalysisResult):
        if result.needs_review and self.queue is not None:
            try:
                self.queue.enqueue(text, result.to_dict())
            except Exception:
                log.exception("could not enqueue review item")  # analysis result is still returned


def build_default_analyzer(review_queue=None, config: Config | None = None) -> ScamAnalyzer:
    """Wire the reference pieces together (local blocklist + mock LLM). Replace with real adapters."""
    import os
    from .intel import LocalBlocklistSource, ThreatIntelAggregator
    from .llm import LLMClassifier
    from .mocks import MockLLM

    cfg = config or Config()
    path = os.path.join(os.path.dirname(__file__), "..", "data", "blocklist.txt")
    src = LocalBlocklistSource.from_file(path) if os.path.exists(path) else LocalBlocklistSource()
    return ScamAnalyzer(ThreatIntelAggregator([src], cfg), LLMClassifier(MockLLM(), cfg), review_queue, cfg)
