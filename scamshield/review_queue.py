"""Human-review queue: in-memory with optional atomic JSON persistence."""
from __future__ import annotations

import json
import logging
import os
import threading
import time
import uuid
from dataclasses import asdict, dataclass, field

from .errors import InvalidInputError, ReviewItemNotFound, ReviewStateError
from .models import Verdict

log = logging.getLogger("scamshield.review")


@dataclass
class ReviewItem:
    item_id: str
    message: str
    result: dict
    status: str = "pending"  # pending | resolved
    created_at: float = field(default_factory=time.time)
    resolved_at: float | None = None
    final_verdict: str | None = None
    reviewer: str | None = None
    notes: str = ""


class ReviewQueue:
    def __init__(self, path: str | None = None):
        self.path = path
        self._items: dict[str, ReviewItem] = {}
        self._lock = threading.RLock()
        if path:
            self._load()

    def _load(self):
        if not os.path.exists(self.path):
            return
        try:
            with open(self.path, encoding="utf-8") as f:
                for d in json.load(f):
                    it = ReviewItem(**d)
                    self._items[it.item_id] = it
        except Exception as exc:  # corrupt file must not stop the service
            backup = f"{self.path}.corrupt-{int(time.time())}"
            log.error("review queue file unreadable (%s); moved to %s and starting empty", exc, backup)
            try:
                os.replace(self.path, backup)
            except OSError:
                pass
            self._items = {}

    def _save(self):
        if not self.path:
            return
        tmp = f"{self.path}.tmp"
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump([asdict(i) for i in self._items.values()], f, ensure_ascii=False, indent=2)
        os.replace(tmp, self.path)  # atomic: a crash never leaves a half-written file

    def enqueue(self, message: str, result: dict) -> ReviewItem:
        with self._lock:
            item = ReviewItem(uuid.uuid4().hex[:10], message[:500], result)
            self._items[item.item_id] = item
            self._save()
            return item

    def get(self, item_id: str) -> ReviewItem:
        with self._lock:
            if item_id not in self._items:
                raise ReviewItemNotFound(f"No review item {item_id!r}")
            return self._items[item_id]

    def list(self, status: str | None = "pending") -> list[ReviewItem]:
        with self._lock:
            items = sorted(self._items.values(), key=lambda i: i.created_at)
            return [i for i in items if status in (None, "all") or i.status == status]

    def resolve(self, item_id: str, verdict: str, reviewer: str, notes: str = "") -> ReviewItem:
        try:
            final = Verdict(str(verdict).upper()).value
        except ValueError:
            raise InvalidInputError("invalid_verdict", "verdict must be SAFE, SUSPICIOUS or SCAM")
        if not reviewer or not str(reviewer).strip():
            raise InvalidInputError("missing_reviewer", "reviewer is required")
        with self._lock:
            item = self.get(item_id)
            if item.status == "resolved":
                raise ReviewStateError(f"Item {item_id} was already resolved")
            item.status, item.final_verdict = "resolved", final
            item.reviewer, item.notes, item.resolved_at = str(reviewer).strip(), str(notes)[:1000], time.time()
            self._save()
            return item
