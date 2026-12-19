"""Do verdicts match known cases?"""
from collections import Counter

import pytest

from scamshield.models import Verdict


def test_labeled_set_size_and_coverage(labeled):
    assert len(labeled) >= 20
    assert Counter(d["expected_verdict"] for d in labeled).keys() == {"SAFE", "SUSPICIOUS", "SCAM"}
    cats = {d["category"] for d in labeled}
    for needed in ("fake_job", "bank_kyc", "upi_refund", "courier_fee", "electricity"):
        assert needed in cats
    assert any(c.startswith("legit") for c in cats)


def test_each_labeled_message(analyzer, labeled):
    failures = []
    for d in labeled:
        r = analyzer.analyze(d["text"])
        if r.verdict.value != d["expected_verdict"]:
            failures.append(f"{d['id']}: expected {d['expected_verdict']}, got {r.verdict.value} (score {r.score})")
    assert not failures, "\n".join(failures)


def test_no_missed_scams_and_no_blocked_legit_messages(analyzer, labeled):
    """The two errors that matter most, checked on their own so a regression is obvious."""
    for d in labeled:
        got = analyzer.analyze(d["text"]).verdict
        if d["expected_verdict"] == "SCAM":
            assert got != Verdict.SAFE, f"MISSED SCAM {d['id']}"
        if d["expected_verdict"] == "SAFE":
            assert got != Verdict.SCAM, f"FALSE ALARM {d['id']}"


def test_every_scam_verdict_has_reasons(analyzer, labeled):
    for d in labeled:
        r = analyzer.analyze(d["text"])
        if r.verdict != Verdict.SAFE:
            assert r.reasons, d["id"]


def test_results_are_deterministic(analyzer, labeled):
    for d in labeled[:8]:
        a, b = analyzer.analyze(d["text"]), analyzer.analyze(d["text"])
        assert (a.verdict, a.score) == (b.verdict, b.score)


def test_known_bad_domain_forces_scam_even_with_mild_text(make_analyzer):
    r = make_analyzer().analyze("Hi, please check http://hdfc-netbanking-secure.click now")
    assert r.verdict == Verdict.SCAM


def test_legit_messages_dont_land_in_review_queue(make_analyzer, queue, labeled):
    a = make_analyzer(queue=queue)
    for d in labeled:
        if d["category"].startswith("legit"):
            a.analyze(d["text"])
    assert queue.list("pending") == []
