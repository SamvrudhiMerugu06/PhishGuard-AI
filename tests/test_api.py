import pytest
from fastapi.testclient import TestClient

from scamshield.api import create_app
from scamshield.mocks import MockIntelSource, MockLLM

SCAM = "Dear customer, your SBI account will be blocked today. Update KYC immediately: http://sbi-kyc-update.xyz/login"


@pytest.fixture
def client(analyzer, queue):
    return TestClient(create_app(analyzer, queue), raise_server_exceptions=False)


def test_health(client):
    r = client.get("/health")
    assert r.status_code == 200 and r.json()["status"] == "ok"


def test_analyze_scam(client):
    r = client.post("/analyze", json={"message": SCAM})
    assert r.status_code == 200
    body = r.json()
    assert body["verdict"] == "SCAM" and body["entities"]["domains"] == ["sbi-kyc-update.xyz"]
    assert 0 <= body["score"] <= 100 and 0 <= body["confidence"] <= 1


@pytest.mark.parametrize("payload,status,code", [
    ({}, 422, "empty_message"),
    ({"message": None}, 422, "empty_message"),
    ({"message": ""}, 422, "empty_message"),
    ({"message": "   "}, 422, "empty_message"),
    ({"message": 123}, 422, "invalid_type"),
    ({"message": ["a"]}, 422, "invalid_type"),
    ({"message": "x" * 6000}, 413, "too_long"),
    ({"wrong_field": "hi"}, 422, "empty_message"),
])
def test_bad_messages(client, payload, status, code):
    r = client.post("/analyze", json=payload)
    assert r.status_code == status
    assert r.json()["error"]["code"] == code


@pytest.mark.parametrize("raw", ["not json", "{bad", "", "[1,2]", '"just a string"', "null"])
def test_malformed_bodies(client, raw):
    r = client.post("/analyze", content=raw, headers={"content-type": "application/json"})
    assert r.status_code == 400
    assert r.json()["error"]["code"] in ("malformed_json", "invalid_body")


def test_wrong_method_and_unknown_route(client):
    assert client.get("/analyze").status_code == 405
    assert client.get("/nope").status_code == 404


def test_rate_limit_returns_429_with_retry_after(analyzer, queue):
    now = [0.0]
    c = TestClient(create_app(analyzer, queue, rate_limit_per_min=3, clock=lambda: now[0]),
                   raise_server_exceptions=False)
    for _ in range(3):
        assert c.post("/analyze", json={"message": "hello there"}).status_code == 200
    r = c.post("/analyze", json={"message": "hello there"})
    assert r.status_code == 429 and int(r.headers["Retry-After"]) >= 1
    now[0] = 61  # window passed
    assert c.post("/analyze", json={"message": "hello there"}).status_code == 200


def test_unexpected_crash_returns_clean_500(queue):
    class Boom:
        queue = None
        def analyze(self, m):
            raise RuntimeError("secret internals")
    c = TestClient(create_app(Boom(), queue), raise_server_exceptions=False)
    r = c.post("/analyze", json={"message": "hi"})
    assert r.status_code == 500
    assert r.json() == {"error": {"code": "internal_error", "message": "Unexpected server error."}}  # no leak


def test_outage_still_200_with_degraded_flag(make_analyzer, queue):
    a = make_analyzer(sources=[MockIntelSource("a", always_fail=ConnectionError("x"))],
                      llm_client=MockLLM(always_raw="junk"))
    c = TestClient(create_app(a, queue), raise_server_exceptions=False)
    r = c.post("/analyze", json={"message": SCAM})
    assert r.status_code == 200 and r.json()["degraded"] is True and r.json()["verdict"] == "SCAM"


def test_review_endpoints_validation(client):
    assert client.get("/review-queue?status=bogus").status_code == 422
    assert client.post("/review-queue/missing/resolve", json={"verdict": "SAFE", "reviewer": "a"}).status_code == 404
    assert client.post("/review-queue/x/resolve", content="nope", headers={"content-type": "application/json"}).status_code == 400
