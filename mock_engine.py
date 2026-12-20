from fastapi import FastAPI

app = FastAPI()

@app.post("/analyze")
def analyze(body: dict):
    msg = body.get("message", "").lower()
    if "http" in msg or "fee" in msg:
        return {
            "verdict": "scam", "confidence": 0.9, "scamType": "bank phishing",
            "redFlags": ["Asks you to verify urgently", "Contains a suspicious link"],
            "explanation": "This looks like a scam. Do not click the link or share any details.",
            "entities": [{"type": "url", "value": "http://sbi-secure-login.xyz", "intel": "mock result"}],
        }
    return {
        "verdict": "safe", "confidence": 0.9, "scamType": "other", "redFlags": [],
        "explanation": "Nothing suspicious was found.", "entities": [],
    }