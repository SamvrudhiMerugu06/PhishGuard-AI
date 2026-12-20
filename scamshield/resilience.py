"""Retry with backoff, hard timeouts, and a small circuit breaker."""
from __future__ import annotations

import logging
import random
import time
from concurrent.futures import ThreadPoolExecutor
from concurrent.futures import TimeoutError as FuturesTimeout

from .errors import LLMResponseError, LLMTimeoutError, RateLimitError, SourceUnavailableError

log = logging.getLogger("scamshield.resilience")

TRANSIENT = (SourceUnavailableError, RateLimitError, LLMTimeoutError, LLMResponseError,
             TimeoutError, ConnectionError)


def retry(fn, *, attempts: int = 3, base_delay: float = 0.5, max_delay: float = 8.0,
          max_rate_limit_wait: float = 5.0, retry_on=TRANSIENT, sleep=time.sleep,
          jitter: float = 0.1, rng: random.Random | None = None):
    """Call fn() up to `attempts` times.

    * exponential backoff between attempts
    * a RateLimitError's retry_after is honoured, unless it is longer than
      max_rate_limit_wait, in which case we give up immediately (caller falls back)
    * non-transient exceptions propagate at once
    """
    rng = rng or random
    last: Exception | None = None
    for attempt in range(1, attempts + 1):
        try:
            return fn()
        except retry_on as exc:
            last = exc
            if attempt == attempts:
                break
            if isinstance(exc, RateLimitError) and exc.retry_after is not None:
                if exc.retry_after > max_rate_limit_wait:
                    log.warning("rate limited for %.1fs (> %.1fs cap); not waiting", exc.retry_after, max_rate_limit_wait)
                    break
                delay = exc.retry_after
            else:
                delay = min(max_delay, base_delay * (2 ** (attempt - 1)))
                if jitter:
                    delay += rng.uniform(0, delay * jitter)
            log.info("attempt %d/%d failed (%s); retrying in %.2fs", attempt, attempts, exc, delay)
            sleep(delay)
    assert last is not None
    raise last


def call_with_timeout(fn, timeout: float, exc_cls=LLMTimeoutError):
    """Run fn() in a worker thread and raise exc_cls if it exceeds `timeout` seconds."""
    ex = ThreadPoolExecutor(max_workers=1)
    fut = ex.submit(fn)
    try:
        return fut.result(timeout=timeout)
    except FuturesTimeout:
        fut.cancel()
        raise exc_cls(f"call exceeded {timeout}s")
    finally:
        ex.shutdown(wait=False)


class CircuitBreaker:
    """Stop hammering a source that keeps failing; try again after a cool-down."""

    def __init__(self, failure_threshold: int = 5, cooldown_s: float = 30.0, clock=time.monotonic):
        self.failure_threshold = failure_threshold
        self.cooldown_s = cooldown_s
        self.clock = clock
        self._failures = 0
        self._opened_at: float | None = None

    def allow(self) -> bool:
        if self._opened_at is None:
            return True
        if self.clock() - self._opened_at >= self.cooldown_s:
            return True  # half-open: let one attempt through
        return False

    def record_success(self):
        self._failures = 0
        self._opened_at = None

    def record_failure(self):
        self._failures += 1
        if self._failures >= self.failure_threshold:
            self._opened_at = self.clock()

    @property
    def is_open(self) -> bool:
        return not self.allow()
