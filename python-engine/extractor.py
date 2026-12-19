
import re
from urllib.parse import urlparse


def extract_urls(message: str):
    """Extract URLs from a message."""
    pattern = r'https?://[^\s<>"\']+|www\.[^\s<>"\']+'
    urls = re.findall(pattern, message, re.IGNORECASE)

    # Remove punctuation accidentally captured at the end
    return list(dict.fromkeys(
        url.rstrip(".,!?;:)]}") for url in urls
    ))


def extract_emails(message: str):
    """Extract email addresses."""
    pattern = r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b'
    return list(dict.fromkeys(re.findall(pattern, message)))


def extract_phone_numbers(message: str):
    """Extract Indian mobile phone numbers."""
    pattern = r'(?<!\d)(?:\+91[\s-]?|91[\s-]?)?[6-9]\d{9}(?!\d)'
    numbers = re.findall(pattern, message)

    cleaned = []
    for number in numbers:
        digits = re.sub(r'\D', '', number)
        if len(digits) == 12 and digits.startswith("91"):
            digits = digits[2:]
        if len(digits) == 10:
            cleaned.append(digits)

    return list(dict.fromkeys(cleaned))


def extract_upi_ids(message: str):
    """Extract UPI IDs."""
    pattern = r'\b[A-Za-z0-9._-]+@[A-Za-z][A-Za-z0-9.-]*\b'
    return list(dict.fromkeys(re.findall(pattern, message)))


def extract_sender_domain(sender: str | None):
    """Extract domain from a sender email address."""
    if not sender:
        return None

    email_match = re.search(
        r'[A-Za-z0-9._%+-]+@([A-Za-z0-9.-]+\.[A-Za-z]{2,})',
        sender
    )

    if email_match:
        return email_match.group(1).lower()

    return None


def extract_email_headers(headers: str):
    """Extract important email header information."""

    if not headers:
        return {
            "from": None,
            "reply_to": None,
            "return_path": None,
            "received": [],
            "authentication_results": []
        }

    # Extract individual header fields
    from_match = re.search(
        r'(?im)^From:\s*(.+)$', headers
    )

    reply_match = re.search(
        r'(?im)^Reply-To:\s*(.+)$', headers
    )

    return_match = re.search(
        r'(?im)^Return-Path:\s*(.+)$', headers
    )

    received = re.findall(
        r'(?im)^Received:\s*(.+)$', headers
    )

    authentication = re.findall(
        r'(?im)^Authentication-Results:\s*(.+)$',
        headers
    )

    return {
        "from": from_match.group(1).strip() if from_match else None,
        "reply_to": reply_match.group(1).strip() if reply_match else None,
        "return_path": return_match.group(1).strip() if return_match else None,
        "received": received,
        "authentication_results": authentication
    }

   
def extract_entities(
    message: str,
    sender: str | None = None,
    headers: str | None = None
):
    """Extract all supported entities from a message."""

    return {
        "urls": extract_urls(message),
        "emails": extract_emails(message),
        "phone_numbers": extract_phone_numbers(message),
        "upi_ids": extract_upi_ids(message),
        "sender_domain": extract_sender_domain(sender),
        "email_headers": extract_email_headers(headers)
    }
