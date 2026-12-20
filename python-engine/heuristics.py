
import re
from difflib import SequenceMatcher
from urllib.parse import urlparse

TRUSTED_DOMAINS = [
    # Indian banks
    "sbi.co.in",
    "hdfcbank.com",
    "icicibank.com",
    "axisbank.com",
    "kotak.com",
    "bankofbaroda.in",

    # Payment services
    "paytm.com",
    "phonepe.com",
    "googlepay.com",
    "razorpay.com",

    # Popular websites
    "google.com",
    "amazon.in",
    "amazon.com",
    "flipkart.com",
    "paypal.com",
    "microsoft.com",
]

def detect_lookalike_domains(urls):
    suspicious_domains = []

    for url in urls:
        domain = urlparse(url).hostname

        if not domain:
            continue

        domain = domain.lower()

        for trusted in TRUSTED_DOMAINS:
            similarity = SequenceMatcher(
                None, domain, trusted
            ).ratio()

            if similarity >= 0.80 and domain != trusted:
                suspicious_domains.append({
                    "suspicious_domain": domain,
                    "trusted_domain": trusted,
                    "similarity": round(similarity * 100, 2)
                })
                break

    return suspicious_domains

# Suspicious phrases and their risk weights
SCAM_PATTERNS = {
    "job_registration_fee": {
        "patterns": [
            r"registration fee",
            r"pay.*(?:to get|for).*job",
            r"job.*(?:processing fee|joining fee)",
            r"interview fee",
            r"security deposit.*job",
        ],
        "score": 30,
        "description": "The message asks for money in connection with a job offer."
    },

    "bank_kyc": {
        "patterns": [
            r"kyc.*(?:update|expire|verify)",
            r"account.*(?:blocked|suspended|deactivated)",
            r"pan card.*(?:update|link)",
            r"bank account.*(?:blocked|suspended)",
        ],
        "score": 25,
        "description": "The message uses bank KYC or account suspension language."
    },

    "urgency": {
        "patterns": [
            r"act immediately",
            r"urgent action",
            r"within \d+ hours",
            r"account.*blocked today",
            r"last chance",
            r"immediately",
        ],
        "score": 15,
        "description": "The message pressures the recipient to act quickly."
    },

    "upi_refund": {
        "patterns": [
            r"claim.*refund",
            r"receive.*refund",
            r"upi.*(?:refund|cashback)",
            r"scan.*qr.*(?:receive|get).*money",
        ],
        "score": 25,
        "description": "The message contains potentially suspicious refund or UPI payment instructions."
    },

    "courier_fee": {
        "patterns": [
            r"courier.*(?:fee|charges|customs)",
            r"parcel.*(?:held|blocked)",
            r"pay.*delivery.*fee",
            r"package.*(?:undelivered|on hold)",
        ],
        "score": 25,
        "description": "The message requests payment or action regarding a courier or parcel."
    },

    "electricity_scam": {
        "patterns": [
            r"electricity.*(?:disconnected|cut off)",
            r"power.*(?:disconnected|cut off)",
            r"electricity bill.*(?:pending|unpaid)",
            r"pay.*electricity.*bill.*immediately",
        ],
        "score": 25,
        "description": "The message uses electricity disconnection or unpaid bill warnings."
    }
}


# Common shortened URL services
SHORT_URL_DOMAINS = {
    "bit.ly",
    "tinyurl.com",
    "t.co",
    "is.gd",
    "cutt.ly",
    "rebrand.ly"
}


def detect_suspicious_patterns(message: str):
    """Detect suspicious language in a message."""

    detected = []

    for scam_type, details in SCAM_PATTERNS.items():

        for pattern in details["patterns"]:

            if re.search(pattern, message, re.IGNORECASE):

                detected.append({
                    "type": scam_type,
                    "description": details["description"],
                    "score": details["score"]
                })

                # Avoid counting the same category multiple times
                break

    return detected


def detect_suspicious_links(urls: list):
    """Identify URL characteristics that need further checking."""

    findings = []

    for url in urls:

        domain = url.split("/")[2].lower() if "://" in url else ""

        if domain.startswith("www."):
            domain = domain[4:]

        if domain in SHORT_URL_DOMAINS:
            findings.append({
                "type": "shortened_url",
                "description": f"Shortened URL detected: {url}",
                "score": 20
            })

        if url.lower().startswith("http://"):
            findings.append({
                "type": "insecure_http",
                "description": f"Unencrypted HTTP link detected: {url}",
                "score": 10
            })

    return findings


def detect_email_header_issues(email_headers: dict):
    """Detect suspicious email header characteristics."""

    findings = []

    if not email_headers:
        return findings

    # Check SPF, DKIM and DMARC authentication results
    authentication_results = " ".join(
        email_headers.get("authentication_results", [])
    ).lower()

    auth_failures = re.findall(
        r'\b(spf|dkim|dmarc)=(fail|softfail|permerror|temperror)\b',
        authentication_results
    )

    for auth_type, result in auth_failures:
        findings.append({
            "type": f"{auth_type}_failure",
            "description": (
                f"Email {auth_type.upper()} authentication "
                f"reported {result}."
            ),
            "score": 10 if result != "temperror" else 5
        })

    # Extract email addresses from From and Reply-To
    from_header = email_headers.get("from")
    reply_to_header = email_headers.get("reply_to")

    if from_header and reply_to_header:

        from_email = re.search(
            r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
            from_header
        )

        reply_email = re.search(
            r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
            reply_to_header
        )

        if from_email and reply_email:

            from_domain = from_email.group().split("@")[1].lower()
            reply_domain = reply_email.group().split("@")[1].lower()

            if from_domain != reply_domain:
                findings.append({
                    "type": "reply_to_mismatch",
                    "description": (
                        f"Reply-To domain ({reply_domain}) "
                        f"differs from From domain ({from_domain})."
                    ),
                    "score": 25
                })

    return findings

def analyze_heuristics(message: str, entities: dict):
    """Calculate preliminary risk based on message indicators."""

    pattern_findings = detect_suspicious_patterns(message)

    link_findings = detect_suspicious_links(
        entities.get("urls", [])
    )

    # Detect lookalike domains
    lookalike_findings = detect_lookalike_domains(
        entities.get("urls", [])
    )

     # Detect suspicious email headers
    header_findings = detect_email_header_issues(
    entities.get("email_headers", {})
    )

    all_findings = (
    pattern_findings
    + link_findings
    + header_findings
    )

    # Add lookalike-domain findings to risk analysis
    for item in lookalike_findings:
        all_findings.append({
            "type": "lookalike_domain",
            "description": (
                f"Domain {item['suspicious_domain']} resembles "
                f"{item['trusted_domain']} "
                f"({item['similarity']}% similarity)."
            ),
            "score": 25
        })

    # Add risk points for suspicious payment requests
    if entities.get("upi_ids") and any(
        item["type"] in [
            "job_registration_fee",
            "upi_refund",
            "courier_fee"
        ]
        for item in pattern_findings
    ):
        all_findings.append({
            "type": "payment_identifier",
            "description": "A UPI ID is present alongside a suspicious payment-related message.",
            "score": 15
        })

    risk_score = min(
        100,
        sum(item["score"] for item in all_findings)
    )

    if risk_score >= 70:
        risk_level = "High"
    elif risk_score >= 35:
        risk_level = "Medium"
    elif risk_score > 0:
        risk_level = "Low"
    else:
        risk_level = "No obvious indicators"

    return {
        "risk_score": risk_score,
        "risk_level": risk_level,
        "red_flags": all_findings
    }

