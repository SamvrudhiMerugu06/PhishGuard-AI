
import json
from llm_analyzer import analyze_with_llm

test_message = """
Congratulations! You are selected for a job.
Pay Rs. 500 registration fee immediately.
Visit https://bit.ly/joboffer.
Contact 9876543210.
UPI: joboffer@oksbi
"""

test_entities = {
    "urls": ["https://bit.ly/joboffer"],
    "emails": [],
    "phone_numbers": ["9876543210"],
    "upi_ids": ["joboffer@oksbi"],
    "sender_domain": "fakecompany.in"
}

test_heuristics = {
    "risk_score": 80,
    "risk_level": "High",
    "red_flags": [
        "job_registration_fee",
        "urgency",
        "shortened_url",
        "payment_identifier"
    ]
}

test_threat_intel = {
    "url_results": [],
    "sender_domain_result": {
        "status": "unknown",
        "message": "Not checked in this test"
    }
}

result = analyze_with_llm(
    test_message,
    "recruitment@fakecompany.in",
    test_entities,
    test_heuristics,
    test_threat_intel
)

print(json.dumps(result, indent=4))
