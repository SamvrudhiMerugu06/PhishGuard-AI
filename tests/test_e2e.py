"""End to end through the HTTP API: message in -> verdict -> review queue -> human decision."""
import pytest
from fastapi.testclient import TestClient

from scamshield.api import create_app
from scamshield.mocks import MockIntelSource, MockLLM

REVIEW_MSG = "Your Paytm KYC expires soon. Re-verify now: https://quick-help.top/kyc"


@pytest.fixture
def client(make_analyzer, queue):
    sources = [MockIntelSource("virustotal", malicious=["quick-help.top"]), MockIntelSource("safebrowsing")]
    a = make_analyzer(sources=sources, queue=queue)
    return TestClient(create_app(a, queue), raise_server_exceptions=False)


def test_full_lifecycle(client):
    # 1. a clean message
    safe = client.post("/analyze", json={"message": "Hi, your appointment is confirmed for 5 PM tomorrow."}).json()
    assert safe["verdict"] == "SAFE" and not safe["needs_review"]

    # 2. a clear scam
    scam = client.post("/analyze", json={"message": "Pay Rs 999 registration fee to confirm your work from home job. Join WhatsApp: wa.me/919876543210"}).json()
    assert scam["verdict"] == "SCAM" and "9876543210" in scam["entities"]["phones"]

    # 3. an ambiguous one lands in the queue
    amb = client.post("/analyze", json={"message": REVIEW_MSG}).json()
    assert amb["needs_review"] and any("disagree" in r for r in amb["review_reasons"])
    assert client.get("/health").json()["review_pending"] == 1

    items = client.get("/review-queue").json()["items"]
    assert len(items) == 1 and items[0]["result"]["message_id"] == amb["message_id"]

    # 4. a human resolves it
    res = client.post(f"/review-queue/{items[0]['item_id']}/resolve",
                      json={"verdict": "SCAM", "reviewer": "priya", "notes": "phishing kit"})
    assert res.status_code == 200 and res.json()["final_verdict"] == "SCAM"
    assert client.get("/review-queue").json()["items"] == []
    assert len(client.get("/review-queue?status=resolved").json()["items"]) == 1

    # 5. can't resolve twice
    again = client.post(f"/review-queue/{items[0]['item_id']}/resolve", json={"verdict": "SAFE", "reviewer": "bob"})
    assert again.status_code == 409


def test_default_wiring_works_without_any_setup():
    """create_app() with no arguments must produce a working service."""
    c = TestClient(create_app(), raise_server_exceptions=False)
    r = c.post("/analyze", json={"message": "Your electricity connection will be disconnected tonight. Call officer 9123456780 immediately"})
    assert r.status_code == 200 and r.json()["verdict"] in ("SCAM", "SUSPICIOUS")
