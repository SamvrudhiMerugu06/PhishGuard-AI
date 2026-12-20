import pytest

from scamshield.errors import LLMTimeoutError, RateLimitError, SourceUnavailableError
from scamshield.resilience import CircuitBreaker, call_with_timeout, retry
import time


def flaky(n, exc=SourceUnavailableError("down"), result="ok"):
    state = {"calls": 0}

    def fn():
        state["calls"] += 1
        if state["calls"] <= n:
            raise exc
        return result
    return fn, state


def test_retry_succeeds_after_transient_failures():
    fn, st = flaky(2)
    slept = []
    assert retry(fn, attempts=3, sleep=slept.append, jitter=0) == "ok"
    assert st["calls"] == 3
    assert slept == [0.5, 1.0]  # exponential backoff


def test_retry_gives_up_after_max_attempts():
    fn, st = flaky(10)
    with pytest.raises(SourceUnavailableError):
        retry(fn, attempts=3, sleep=lambda s: None)
    assert st["calls"] == 3


def test_non_transient_error_not_retried():
    fn, st = flaky(5, exc=ValueError("bug"))
    with pytest.raises(ValueError):
        retry(fn, attempts=3, sleep=lambda s: None)
    assert st["calls"] == 1


def test_backoff_capped_at_max_delay():
    fn, _ = flaky(4)
    slept = []
    retry(fn, attempts=5, base_delay=4, max_delay=6, sleep=slept.append, jitter=0)
    assert slept == [4, 6, 6, 6]


def test_rate_limit_retry_after_is_honoured():
    fn, st = flaky(1, exc=RateLimitError("429", retry_after=2.0))
    slept = []
    assert retry(fn, attempts=3, sleep=slept.append) == "ok"
    assert slept == [2.0]


def test_rate_limit_with_long_retry_after_fails_fast():
    fn, st = flaky(5, exc=RateLimitError("429", retry_after=300))
    slept = []
    with pytest.raises(RateLimitError):
        retry(fn, attempts=3, max_rate_limit_wait=5, sleep=slept.append)
    assert st["calls"] == 1 and slept == []  # didn't wait 5 minutes


def test_timeout_raises_llm_timeout():
    with pytest.raises(LLMTimeoutError):
        call_with_timeout(lambda: time.sleep(0.5), timeout=0.05)


def test_timeout_returns_fast_result():
    assert call_with_timeout(lambda: 42, timeout=1) == 42


def test_timeout_propagates_inner_exceptions():
    def boom():
        raise ValueError("inner")
    with pytest.raises(ValueError):
        call_with_timeout(boom, timeout=1)


def test_circuit_breaker_opens_and_recovers():
    now = [0.0]
    br = CircuitBreaker(failure_threshold=3, cooldown_s=30, clock=lambda: now[0])
    assert br.allow()
    for _ in range(3):
        br.record_failure()
    assert not br.allow()          # open
    now[0] = 29
    assert not br.allow()
    now[0] = 31
    assert br.allow()              # half-open after cool-down
    br.record_success()
    assert br.allow() and not br.is_open


def test_success_resets_failure_count():
    br = CircuitBreaker(failure_threshold=2, cooldown_s=10)
    br.record_failure(); br.record_success(); br.record_failure()
    assert br.allow()
