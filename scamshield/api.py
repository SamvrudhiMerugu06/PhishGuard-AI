"""FastAPI layer: strict body handling, consistent error JSON, per-client rate limit."""
from __future__ import annotations

import logging
import time
from collections import defaultdict, deque

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from starlette.concurrency import run_in_threadpool

from .errors import InvalidInputError, RateLimitError, ScamShieldError
from .pipeline import ScamAnalyzer, build_default_analyzer
from .review_queue import ReviewQueue

log = logging.getLogger("scamshield.api")


def _err(code: str, message: str, status: int, headers: dict | None = None):
    return JSONResponse({"error": {"code": code, "message": message}}, status_code=status, headers=headers)


def create_app(analyzer: ScamAnalyzer | None = None, queue: ReviewQueue | None = None,
               rate_limit_per_min: int = 60, clock=time.monotonic) -> FastAPI:
    queue = queue or (analyzer.queue if analyzer and analyzer.queue else ReviewQueue())
    if analyzer is None:
        analyzer = build_default_analyzer(queue)
    elif analyzer.queue is None:
        analyzer.queue = queue

    app = FastAPI(title="ScamShield API")
    hits: dict[str, deque] = defaultdict(deque)

    def check_rate(client: str):
        now, window = clock(), 60.0
        q = hits[client]
        while q and now - q[0] >= window:
            q.popleft()
        if len(q) >= rate_limit_per_min:
            raise RateLimitError("Too many requests", retry_after=max(1.0, window - (now - q[0])))
        q.append(now)

    @app.exception_handler(ScamShieldError)
    async def _domain_error(_, exc: ScamShieldError):
        headers = None
        if isinstance(exc, RateLimitError) and exc.retry_after:
            headers = {"Retry-After": str(int(exc.retry_after) + 1)}
        return _err(exc.code, str(exc), exc.http_status, headers)

    @app.exception_handler(Exception)
    async def _unexpected(_, exc: Exception):
        log.exception("unhandled error")
        return _err("internal_error", "Unexpected server error.", 500)

    @app.get("/health")
    async def health():
        return {"status": "ok", "review_pending": len(queue.list("pending"))}

    @app.post("/analyze")
    async def analyze(request: Request):
        check_rate(request.client.host if request.client else "unknown")
        try:
            body = await request.json()
        except Exception:
            raise InvalidInputError("malformed_json", "Request body must be valid JSON.")
        if not isinstance(body, dict):
            raise InvalidInputError("invalid_body", 'Body must be a JSON object like {"message": "..."}.')
        result = await run_in_threadpool(analyzer.analyze, body.get("message"))
        return result.to_dict()

    @app.get("/review-queue")
    async def review_list(status: str = "pending"):
        if status not in ("pending", "resolved", "all"):
            raise InvalidInputError("invalid_status", "status must be pending, resolved or all")
        from dataclasses import asdict
        return {"items": [asdict(i) for i in queue.list(status)]}

    @app.post("/review-queue/{item_id}/resolve")
    async def review_resolve(item_id: str, request: Request):
        try:
            body = await request.json()
        except Exception:
            raise InvalidInputError("malformed_json", "Request body must be valid JSON.")
        if not isinstance(body, dict):
            raise InvalidInputError("invalid_body", "Body must be a JSON object.")
        from dataclasses import asdict
        item = queue.resolve(item_id, body.get("verdict"), body.get("reviewer"), body.get("notes", ""))
        return asdict(item)

    return app
