from scamshield.config import Config
from scamshield.errors import RateLimitError, SourceUnavailableError
from scamshield.intel import LocalBlocklistSource, ThreatIntelAggregator
from scamshield.mocks import MockIntelSource
from scamshield.models import ThreatReport

CFG = Config(retry_base_delay_s=0.0)


def agg(*sources, sleeps=None):
    return ThreatIntelAggregator(sources, CFG, sleep=(sleeps.append if sleeps is not None else lambda s: None))


def test_all_sources_healthy():
    r = agg(MockIntelSource("a", malicious=["evil.xyz"]), MockIntelSource("b")).lookup(["evil.xyz"])
    assert r.sources_ok == ["a", "b"] and not r.sources_failed
    assert r.malicious_indicators() == {"evil.xyz": ["a"]}


def test_one_source_down_falls_back_to_the_rest():
    down = MockIntelSource("vt", always_fail=SourceUnavailableError("503"))
    r = agg(down, LocalBlocklistSource(["evil.xyz"])).lookup(["evil.xyz"])
    assert r.sources_ok == ["local_blocklist"]
    assert "vt" in r.sources_failed
    assert "evil.xyz" in r.malicious_indicators()
    assert down.calls == CFG.intel_attempts  # retried before giving up


def test_all_sources_down_is_reported_not_raised():
    r = agg(MockIntelSource("a", always_fail=SourceUnavailableError("x")),
            MockIntelSource("b", always_fail=ConnectionError("y"))).lookup(["a.xyz"])
    assert r.all_failed and set(r.sources_failed) == {"a", "b"}


def test_transient_failure_recovers_within_retries():
    src = MockIntelSource("vt", malicious=["evil.xyz"], failures=[SourceUnavailableError("blip")])
    r = agg(src).lookup(["evil.xyz"])
    assert r.sources_ok == ["vt"] and src.calls == 2


def test_rate_limit_short_wait_then_success():
    sleeps = []
    src = MockIntelSource("vt", failures=[RateLimitError("429", retry_after=2.0)])
    r = agg(src, sleeps=sleeps).lookup(["a.xyz"])
    assert r.sources_ok == ["vt"] and sleeps == [2.0]


def test_rate_limit_long_wait_skips_source_immediately():
    sleeps = []
    src = MockIntelSource("vt", always_fail=RateLimitError("429", retry_after=600))
    r = agg(src, MockIntelSource("b"), sleeps=sleeps).lookup(["a.xyz"])
    assert "vt" in r.sources_failed and r.sources_ok == ["b"]
    assert src.calls == 1 and sleeps == []


def test_buggy_source_does_not_crash_pipeline():
    r = agg(MockIntelSource("bug", always_fail=KeyError("oops")), MockIntelSource("ok")).lookup(["a.xyz"])
    assert r.sources_ok == ["ok"] and "KeyError" in r.sources_failed["bug"]


def test_malformed_reports_are_ignored():
    class Garbage(MockIntelSource):
        def check(self, indicators):
            return ["not a report", None, ThreatReport("unrelated.com", True, "g")]
    r = agg(Garbage("g")).lookup(["a.xyz"])
    assert r.reports == [] and r.sources_ok == ["g"]


def test_no_indicators_means_no_calls():
    src = MockIntelSource("a")
    r = agg(src).lookup([])
    assert src.calls == 0 and r.reports == []


def test_disagreement_detected():
    r = agg(MockIntelSource("a", malicious=["x.xyz"]), MockIntelSource("b")).lookup(["x.xyz"])
    assert r.disagreements() == {"x.xyz"}


def test_circuit_breaker_stops_calling_dead_source():
    cfg = Config(retry_base_delay_s=0.0, intel_attempts=1, breaker_failures=2, breaker_cooldown_s=60)
    dead = MockIntelSource("dead", always_fail=SourceUnavailableError("x"))
    a = ThreatIntelAggregator([dead], cfg, sleep=lambda s: None)
    for _ in range(5):
        a.lookup(["a.xyz"])
    assert dead.calls == 2  # breaker opened after 2 failures
    assert "circuit open" in a.lookup(["a.xyz"]).sources_failed["dead"]


def test_local_blocklist_matches_subdomains_only_on_boundary():
    s = LocalBlocklistSource(["evil.xyz"])
    got = {r.indicator: r.malicious for r in s.check(["evil.xyz", "login.evil.xyz", "notevil.xyz"])}
    assert got == {"evil.xyz": True, "login.evil.xyz": True, "notevil.xyz": False}


def test_blocklist_hit_is_not_contested_by_a_source_that_simply_has_no_record():
    r = agg(LocalBlocklistSource(["x.xyz"]), MockIntelSource("b")).lookup(["x.xyz"])
    assert r.malicious_indicators() == {"x.xyz": ["local_blocklist"]}
    assert r.disagreements() == set()
