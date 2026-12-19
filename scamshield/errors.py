"""Typed errors so every failure mode can be handled (and tested) explicitly."""
from __future__ import annotations


class ScamShieldError(Exception):
    code = "internal_error"
    http_status = 500

    def __init__(self, message: str = "", code: str | None = None):
        super().__init__(message or self.code)
        if code:
            self.code = code


class InvalidInputError(ScamShieldError):
    code = "invalid_input"
    http_status = 422

    def __init__(self, code: str, message: str):
        super().__init__(message, code)
        if code == "too_long":
            self.http_status = 413
        elif code in ("malformed_json", "invalid_body"):
            self.http_status = 400


class RateLimitError(ScamShieldError):
    code = "rate_limited"
    http_status = 429

    def __init__(self, message: str = "Rate limit exceeded", retry_after: float | None = None):
        super().__init__(message)
        self.retry_after = retry_after


class SourceUnavailableError(ScamShieldError):
    code = "source_unavailable"
    http_status = 503


class LLMTimeoutError(ScamShieldError):
    code = "llm_timeout"
    http_status = 504


class LLMResponseError(ScamShieldError):
    """LLM answered, but not with something we can use (bad JSON, unknown label...)."""
    code = "llm_bad_response"
    http_status = 502


class ReviewItemNotFound(ScamShieldError):
    code = "review_item_not_found"
    http_status = 404


class ReviewStateError(ScamShieldError):
    code = "review_item_already_resolved"
    http_status = 409
