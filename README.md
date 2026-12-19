# PhishGuard-AI

## ScamShield – Member 4: Validation, Error Handling & Testing

Everything needed to validate verdicts, handle pipeline failures, and test the ScamShield application.

## Installation and Execution

```bash
pip install -r requirements.txt
python -m pytest -q
python scripts/evaluate.py -v
python demo/run_demo.py
uvicorn scamshield.api:create_app --factory
```

## Project Structure

| Folder / File | Purpose |
|---|---|
| `scamshield/validation.py` | Input, entity and result validation |
| `scamshield/resilience.py` | Retry, timeout and circuit breaker |
| `scamshield/intel.py` | Threat intelligence and fallback handling |
| `scamshield/llm.py` | LLM timeout, retry and response validation |
| `scamshield/pipeline.py` | Scam analysis and verdict generation |
| `scamshield/review_queue.py` | Human review queue |
| `scamshield/api.py` | FastAPI endpoints and error handling |
| `tests/` | Automated testing |
| `tests/data/labeled_messages.json` | Labeled scam and legitimate messages |
| `scripts/evaluate.py` | Accuracy and confusion matrix evaluation |
| `demo/run_demo.py` | Demonstration scenarios |

## Testing

The project includes a labeled set of 23 messages covering:

- Fake job offers
- Bank KYC scams
- UPI refund scams
- Courier fee scams
- Electricity bill scams
- Lottery and SIM e-KYC scams
- Legitimate messages

The automated tests check input validation, message extraction, API responses, error handling, service failures, human review and end-to-end functionality.

## Error Handling

The application handles:

- Empty and invalid messages.
- API rate limits.
- Threat intelligence service failures.
- LLM timeouts.
- Retry and fallback mechanisms.

## Demo Scenarios

1. SAFE – Clinic appointment reminder.
2. SUSPICIOUS – Courier address update link.
3. SCAM – SBI KYC phishing.
4. HUMAN REVIEW – Paytm KYC link.
5. Threat intelligence service outage.
6. LLM timeout.
7. Invalid input.

## Human Review

Messages with uncertain verdicts, conflicting results or low confidence are sent to the human review queue for manual verification.

## Important Note

The project uses reference implementations for some modules. Integration with the other team members' actual modules may require adjustments. The labeled test results demonstrate the current implementation's behavior and should not be treated as proof of real-world accuracy.