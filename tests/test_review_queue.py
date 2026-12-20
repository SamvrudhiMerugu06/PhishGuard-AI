import json
import os

import pytest

from scamshield.errors import InvalidInputError, ReviewItemNotFound, ReviewStateError
from scamshield.review_queue import ReviewQueue


def test_enqueue_list_resolve(queue):
    it = queue.enqueue("msg", {"verdict": "SUSPICIOUS"})
    assert [i.item_id for i in queue.list("pending")] == [it.item_id]
    done = queue.resolve(it.item_id, "scam", "priya", "confirmed phishing")
    assert done.status == "resolved" and done.final_verdict == "SCAM"
    assert queue.list("pending") == [] and len(queue.list("resolved")) == 1 and len(queue.list("all")) == 1


def test_unknown_item(queue):
    with pytest.raises(ReviewItemNotFound):
        queue.resolve("nope", "SAFE", "x")


def test_double_resolve_rejected(queue):
    it = queue.enqueue("m", {})
    queue.resolve(it.item_id, "SAFE", "x")
    with pytest.raises(ReviewStateError):
        queue.resolve(it.item_id, "SCAM", "y")


@pytest.mark.parametrize("verdict,reviewer", [("MAYBE", "x"), (None, "x"), ("SAFE", ""), ("SAFE", None)])
def test_invalid_resolution_rejected(queue, verdict, reviewer):
    it = queue.enqueue("m", {})
    with pytest.raises(InvalidInputError):
        queue.resolve(it.item_id, verdict, reviewer)


def test_persistence_roundtrip(tmp_path):
    p = str(tmp_path / "q.json")
    q1 = ReviewQueue(p)
    it = q1.enqueue("hello", {"a": 1})
    q2 = ReviewQueue(p)
    assert q2.get(it.item_id).message == "hello"


def test_corrupt_file_is_quarantined_not_fatal(tmp_path):
    p = tmp_path / "q.json"
    p.write_text("{this is not json")
    q = ReviewQueue(str(p))
    assert q.list("all") == []
    assert any(f.startswith("q.json.corrupt-") for f in os.listdir(tmp_path))
    q.enqueue("works again", {})  # and it can still write


def test_message_stored_is_truncated(queue):
    assert len(queue.enqueue("x" * 10_000, {}).message) == 500
