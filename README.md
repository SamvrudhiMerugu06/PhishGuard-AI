# ScamShield – Member 4: Validation, Error Handling & Testing

Everything needed to validate verdicts, harden the pipeline against failures, and
prove it works (160 tests, 23 labeled messages, end-to-end run, demo scenarios).

```
pip install -r requirements.txt
python -m pytest -q                 # 160 tests, < 1 second, no network needed
python scripts/evaluate.py -v       # accuracy + confusion matrix on the labeled set
python demo/run_demo.py             # one case per verdict + review queue + outage fallbacks
uvicorn scamshield.api:create_app --factory   # run the API
```

## What is in the box

| Folder / file | Purpose |
|---|---|
| `scamshield/validation.py` | **Input** validation (empty, wrong type, bad encoding, too long, control/zero-width chars, full-width look-alikes), **entity** validation (drops malformed/hallucinated URLs, phones, UPI IDs), **result** self-check (score/confidence ranges, verdict consistent with score, reasons present) |
| `scamshield/resilience.py` | `retry` (exponential backoff + jitter, honours `Retry-After`, refuses to wait on very long rate limits), `call_with_timeout`, `CircuitBreaker` |
| `scamshield/intel.py` | Threat-intel aggregator: each source retried independently, failing sources skipped, circuit breaker per source, malformed reports ignored, offline blocklist as an always-on fallback |
| `scamshield/llm.py` | LLM wrapper: timeout + retry, strict JSON parsing (code fences, chatter, synonyms, bad confidence), prompt-injection-safe prompt |
| `scamshield/pipeline.py` | `ScamAnalyzer`: wires it together, computes confidence, decides `needs_review`, **fails safe** (never `SAFE` when it can't analyse) |
| `scamshield/review_queue.py` | Human-review queue (atomic JSON persistence, corrupt-file recovery, double-resolve protection) |
| `scamshield/api.py` | FastAPI: `/analyze`, `/health`, `/review-queue`, `/review-queue/{id}/resolve`, uniform error JSON, per-client rate limit, no stack-trace leaks |
| `tests/data/labeled_messages.json` | 23 labeled messages (see below) |
| `tests/` | validation, extraction, resilience, intel fallback, LLM, pipeline-error, labeled-set, review-queue, API, end-to-end |
| `scripts/evaluate.py` | Accuracy, confusion matrix, per-category results; exits 1 on a missed scam or a blocked legitimate message |
| `demo/run_demo.py` | Demo scenarios |

## Labeled set (23 messages)

* **Fake jobs** (3), **bank KYC** (2), **UPI refund / collect-request** (2), **courier fee** (2),
  **electricity bill** (3), **lottery** (1), **SIM e-KYC** (1)
* **Legitimate** (9): bank debit alert, OTP message with "do not share", Amazon shipping link, clinic
  reminder, bill-paid receipt, family UPI request, SBI safety advisory with official link,
  genuine interview invite ("no fees charged"), electricity reminder.
* Verdict mix: 10 SCAM, 4 SUSPICIOUS, 9 SAFE. Some entries also list expected
  domains / phones / UPI IDs / amounts, which `test_extraction.py` checks.

Two tests guard the errors that matter most: **no SCAM may be called SAFE** and **no SAFE message may be called SCAM**.

## Demo scenarios (`demo/run_demo.py`)

1. SAFE – clinic appointment reminder
2. SUSPICIOUS – courier "update address" link
3. SCAM – SBI KYC phishing (on blocklist)
4. **HUMAN REVIEW** – Paytm KYC link where VirusTotal-mock flags it but Safe-Browsing-mock doesn't; lands in the queue, reviewer resolves it
5. Fallback – all threat-intel sources down (429 + 503)
6. Fallback – LLM timeout
7. Invalid input – empty / None / wrong type

## When a message goes to human review

Any of: score within 5 points of a verdict boundary · AI and rules disagree by two levels
(SAFE vs SCAM) · threat-intel sources disagree · low confidence (<0.6) · SAFE verdict but links could not be checked
· both AI and threat intel down for a non-SAFE message · internal error (fail-safe).

## Plugging in the rest of the team's code  ⚠ read this

I did not have the other members' modules, so `rules.py`, `mocks.py` and `build_default_analyzer()`
are **reference stand-ins** that make this package run on its own. Swap in the real pieces:

* **Threat intel** – subclass `ThreatIntelSource` (`name`, `check(indicators) -> list[ThreatReport]`).
  Raise `RateLimitError(retry_after=...)` / `SourceUnavailableError` on failures.
* **LLM** – subclass `LLMClient` (`complete(prompt) -> str`) around the real model.
* **Scoring** – keep `score_message(text, entities) -> RuleOutcome`, or replace it.
* **Extraction** – if Member 2/3 wrote their own extractor, point `test_extraction.py` at it.
* **Evaluate your real pipeline:** `python scripts/evaluate.py --factory yourpkg.module:build_analyzer`
  (the object needs `.analyze(text)` returning `.verdict` and `.score`).

Assumptions I made – change if your project differs: verdicts are `SAFE / SUSPICIOUS / SCAM`;
score bands are <30 / 30–69 / ≥70 (`Config`); "human review" is a flag + queue, not a fourth verdict.

**Be honest in the report:** the labeled set was written alongside the reference rules, so 100 % on it
shows the plumbing works – it is not evidence of real-world accuracy. Add messages your engine has
never seen (ideally real, anonymised samples) before quoting accuracy numbers.
