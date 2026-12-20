
import logging

from fastapi import FastAPI
from fastapi.responses import JSONResponse
from pydantic import BaseModel

from extractor import extract_entities
from heuristics import analyze_heuristics
from threat_intel import check_all_sources
from llm_analyzer import analyze_with_llm


# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("phishguard")


app = FastAPI(
    title="PhishGuard Analysis Engine",
    description="Scam message extraction and analysis API",
    version="1.0.0"
)


class MessageRequest(BaseModel):
    jobId: str | None = None
    message: str
    sender: str | None = None
    headers: str | None = None


def format_serverpod_response(extracted, heuristic, threat, llm):
    """
    Convert the Python analysis result into the JSON format
    expected by Member 2's Serverpod backend.
    """

    # Get AI analysis
    analysis = (
        llm.get("analysis", {})
        if llm.get("status") == "success"
        else {}
    )

    # Convert AI verdict into Serverpod's lowercase format
    original_verdict = str(
        analysis.get("verdict", "Under Review")
    ).strip().lower()

    verdict_mapping = {
        "scam": "scam",
        "suspicious": "suspicious",
        "no obvious scam indicators": "safe",
        "under review": "unclear"
    }

    verdict = verdict_mapping.get(original_verdict, "unclear")

    # Convert confidence from 0-100 into 0-1
    try:
        confidence = float(analysis.get("confidence", 0)) / 100
        confidence = max(0.0, min(1.0, confidence))
    except (TypeError, ValueError):
        confidence = 0.0

    # Collect heuristic and AI red flags
    red_flags = []

    for flag in heuristic.get("red_flags", []):
        if isinstance(flag, dict):
            description = flag.get("description")
            if description and description not in red_flags:
                red_flags.append(description)

    for flag in analysis.get("red_flags", []):
        if flag and str(flag) not in red_flags:
            red_flags.append(str(flag))

    # Convert extracted entities into one list
    entities = []

    def add_entities(entity_type, values):
        for value in values:
            if value:
                entities.append({
                    "type": entity_type,
                    "value": str(value)
                })

    add_entities("url", extracted.get("urls", []))
    add_entities("email", extracted.get("emails", []))
    add_entities("phone", extracted.get("phone_numbers", []))
    add_entities("upi", extracted.get("upi_ids", []))

    sender_domain = extracted.get("sender_domain")

    if sender_domain:
        add_entities("domain", [sender_domain])

    # Attach threat intelligence to URL entities
    for entity in entities:
        if entity["type"] == "url":
            for result in threat.get("url_results", []):
                if result.get("url") == entity["value"]:

                    vt = result.get("virustotal", {})
                    urlhaus = result.get("urlhaus", {})

                    entity["intel"] = (
                        f"VirusTotal: {vt.get('status', 'unknown')}; "
                        f"URLhaus: {urlhaus.get('status', 'unknown')}"
                    )
                    break

    # Return Serverpod-compatible response
    return {
        "verdict": verdict,
        "confidence": confidence,
        "scamType": analysis.get("scam_type") or "other",
        "redFlags": red_flags,
        "explanation": analysis.get(
            "explanation",
            "The message could not be fully analyzed."
        ),
        "entities": entities
    }


@app.get("/")
def home():
    return {
        "message": "Welcome to PhishGuard Analysis Engine",
        "status": "running"
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "service": "PhishGuard"
    }


@app.post("/extract")
def extract_message(data: MessageRequest):

    if not data.message.strip():
        return JSONResponse(
            status_code=400,
            content={
                "status": "error",
                "message": "Message cannot be empty"
            }
        )

    try:
        extracted_data = extract_entities(
            data.message,
            data.sender,
            data.headers
        )

        return {
            "status": "success",
            "extracted_entities": extracted_data
        }

    except Exception:
        logger.exception("Entity extraction failed")

        return JSONResponse(
            status_code=500,
            content={
                "status": "error",
                "message": "Unable to extract message entities"
            }
        )


@app.post("/analyze")
def analyze_message(data: MessageRequest):

    if not data.message.strip():
        return JSONResponse(
            status_code=400,
            content={
                "status": "error",
                "message": "Message cannot be empty"
            }
        )

    try:

        # Step 1: Extract entities
        extracted_data = extract_entities(
            data.message,
            data.sender,
            data.headers
        )

        # Step 2: Perform heuristic analysis
        heuristic_result = analyze_heuristics(
            data.message,
            extracted_data
        )

        # Step 3: Check threat intelligence
        threat_result = check_all_sources(
            extracted_data.get("urls", []),
            extracted_data.get("sender_domain")
        )

        # Step 4: Perform AI analysis
        llm_result = analyze_with_llm(
            data.message,
            data.sender,
            extracted_data,
            heuristic_result,
            threat_result
        )

        # Step 5: Convert result into Serverpod format
        final_result = format_serverpod_response(
            extracted_data,
            heuristic_result,
            threat_result,
            llm_result
        )

        logger.info(
            "Analysis completed for job: %s",
            data.jobId or "No job ID"
        )

        return final_result

    except Exception:
        logger.exception("Message analysis failed")

        return JSONResponse(
            status_code=500,
            content={
                "status": "error",
                "message": "Unable to complete message analysis"
            }
        )
