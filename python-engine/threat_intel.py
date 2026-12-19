
import os
import base64
from datetime import datetime, timezone
from urllib.parse import urlparse

import requests
import whois
from dotenv import load_dotenv
from concurrent.futures import ThreadPoolExecutor

# Load API keys from .env
load_dotenv()

VIRUSTOTAL_API_KEY = os.getenv("VIRUSTOTAL_API_KEY")
URLHAUS_AUTH_KEY = os.getenv("URLHAUS_AUTH_KEY")

TIMEOUT = 15


# --------------------------------------------------
# 1. VIRUSTOTAL URL CHECK
# --------------------------------------------------

def check_virustotal(url):

    if not VIRUSTOTAL_API_KEY:
        return {
            "status": "not_configured",
            "message": "VirusTotal API key is missing"
        }

    try:
        # Convert URL into VirusTotal's URL identifier
        url_id = base64.urlsafe_b64encode(
            url.encode()
        ).decode().strip("=")

        api_url = f"https://www.virustotal.com/api/v3/urls/{url_id}"

        headers = {
            "x-apikey": VIRUSTOTAL_API_KEY,
            "accept": "application/json"
        }

        response = requests.get(
            api_url,
            headers=headers,
            timeout=TIMEOUT
        )

        if response.status_code == 404:
            return {
                "status": "not_found",
                "message": "No existing URL report found"
            }

        if response.status_code == 429:
            return {
                "status": "rate_limited",
                "message": "VirusTotal API rate limit reached"
            }

        if response.status_code == 401:
            return {
                "status": "error",
                "message": "Invalid VirusTotal API key"
            }

        response.raise_for_status()

        data = response.json()

        stats = data["data"]["attributes"].get(
            "last_analysis_stats", {}
        )

        malicious = stats.get("malicious", 0)
        suspicious = stats.get("suspicious", 0)

        if malicious > 0:
            status = "malicious"
        elif suspicious > 0:
            status = "suspicious"
        else:
            status = "clean"

        return {
            "status": status,
            "malicious": malicious,
            "suspicious": suspicious,
            "harmless": stats.get("harmless", 0),
            "undetected": stats.get("undetected", 0),
            "message": "VirusTotal report retrieved successfully"
        }

    except requests.Timeout:
        return {
            "status": "error",
            "message": "VirusTotal request timed out"
        }

    except requests.RequestException as error:
        return {
            "status": "error",
            "message": f"VirusTotal request failed: {str(error)}"
        }

    except (KeyError, ValueError, TypeError):
        return {
            "status": "error",
            "message": "Invalid VirusTotal response"
        }


# --------------------------------------------------
# 2. URLHAUS URL CHECK
# --------------------------------------------------

def check_urlhaus(url):

    if not URLHAUS_AUTH_KEY:
        return {
            "status": "not_configured",
            "message": "URLhaus Auth-Key is missing"
        }

    try:
        api_url = "https://urlhaus-api.abuse.ch/v1/url/"

        headers = {
            "Auth-Key": URLHAUS_AUTH_KEY
        }

        payload = {
            "url": url
        }

        response = requests.post(
            api_url,
            data=payload,
            headers=headers,
            timeout=TIMEOUT
        )

        if response.status_code == 429:
            return {
                "status": "rate_limited",
                "message": "URLhaus rate limit reached"
            }

        response.raise_for_status()

        data = response.json()

        query_status = data.get("query_status")

        if query_status == "ok":
            return {
                "status": "malicious",
                "threat": data.get("threat"),
                "date_added": data.get("date_added"),
                "url_status": data.get("url_status"),
                "tags": data.get("tags", []),
                "message": "URL found in URLhaus database"
            }

        if query_status == "no_results":
            return {
                "status": "not_found",
                "message": "URL not found in URLhaus database"
            }

        return {
            "status": "error",
            "message": f"URLhaus returned: {query_status}"
        }

    except requests.Timeout:
        return {
            "status": "error",
            "message": "URLhaus request timed out"
        }

    except requests.RequestException as error:
        return {
            "status": "error",
            "message": f"URLhaus request failed: {str(error)}"
        }

    except ValueError:
        return {
            "status": "error",
            "message": "Invalid URLhaus response"
        }


# --------------------------------------------------
# 3. WHOIS DOMAIN AGE CHECK
# --------------------------------------------------

def check_domain_age(domain):

    if not domain:
        return {
            "status": "error",
            "message": "No domain provided"
        }

    try:
        domain_info = whois.whois(domain)

        creation_date = domain_info.creation_date

        if isinstance(creation_date, list):
            creation_date = next(
                (item for item in creation_date if item),
                None
            )

        if not creation_date:
            return {
                "status": "unknown",
                "message": "Domain registration date unavailable"
            }

        if isinstance(creation_date, datetime):

            if creation_date.tzinfo is None:
                creation_date = creation_date.replace(
                    tzinfo=timezone.utc
                )

            current_date = datetime.now(timezone.utc)

            age_days = (
                current_date - creation_date
            ).days

            age_days = max(0, age_days)

            return {
                "status": "success",
                "domain": domain,
                "creation_date": creation_date.isoformat(),
                "age_days": age_days,
                "age_years": round(age_days / 365.25, 2),
                "new_domain": age_days < 180
            }

        return {
            "status": "unknown",
            "message": "Could not interpret domain creation date"
        }

    except Exception as error:
        return {
            "status": "error",
            "message": f"WHOIS lookup failed: {str(error)}"
        }


# --------------------------------------------------
# 4. COMBINE ALL THREAT INTELLIGENCE RESULTS
# --------------------------------------------------
def safe_check(function, *args):
    """Prevent one failed threat-intelligence check from interrupting others."""

    try:
        return function(*args)

    except Exception as error:
        return {
            "status": "error",
            "message": f"Check failed: {str(error)}"
        }
    

def check_all_sources(urls, sender_domain=None):
    """Run threat-intelligence checks concurrently and safely."""

    results = []

    with ThreadPoolExecutor(max_workers=8) as executor:

        pending_checks = []

        for url in urls:

            parsed = urlparse(url)
            domain = parsed.hostname

            # Run independent checks concurrently
            vt_future = executor.submit(
                safe_check, check_virustotal, url
            )

            urlhaus_future = executor.submit(
                safe_check, check_urlhaus, url
            )

            if domain:
                domain_future = executor.submit(
                    safe_check, check_domain_age, domain
                )
            else:
                domain_future = None

            pending_checks.append({
                "url": url,
                "virustotal": vt_future,
                "urlhaus": urlhaus_future,
                "domain_age": domain_future
            })

        # Check sender domain separately
        sender_future = None

        if sender_domain:
            sender_future = executor.submit(
                safe_check, check_domain_age, sender_domain
            )

        # Collect results
        for item in pending_checks:

            result = {
                "url": item["url"],
                "virustotal": item["virustotal"].result(),
                "urlhaus": item["urlhaus"].result(),
                "domain_age": (
                    item["domain_age"].result()
                    if item["domain_age"]
                    else {
                        "status": "error",
                        "message": "Could not extract URL domain"
                    }
                )
            }

            results.append(result)

        sender_result = (
            sender_future.result()
            if sender_future
            else None
        )

    return {
        "url_results": results,
        "sender_domain_result": sender_result
    }
