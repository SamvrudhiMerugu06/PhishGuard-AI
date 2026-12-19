import pytest

from scamshield.errors import InvalidInputError
from scamshield.extractors import extract_entities
from scamshield.models import AnalysisResult, Entities, Verdict
from scamshield.validation import validate_entities, validate_message, validate_result


@pytest.mark.parametrize("bad,code", [
    (None, "empty_message"),
    ("", "empty_message"),
    ("   \n\t  ", "empty_message"),
    ("\x00\x01\x02", "empty_message"),
    ("\u200b\u200b\ufeff", "empty_message"),
    ("!!! ??? ...", "no_content"),
    (12345, "invalid_type"),
    (["a"], "invalid_type"),
    ({"message": "x"}, "invalid_type"),
    (b"\xff\xfe\xfa", "malformed_encoding"),
    ("hello \ud800 world", "malformed_encoding"),
    ("a" * 5001, "too_long"),
])
def test_invalid_messages_rejected_with_specific_code(bad, code):
    with pytest.raises(InvalidInputError) as e:
        validate_message(bad)
    assert e.value.code == code


def test_too_long_maps_to_413():
    with pytest.raises(InvalidInputError) as e:
        validate_message("a" * 6000)
    assert e.value.http_status == 413


def test_valid_message_cleaned():
    assert validate_message("  Hello\x00   world \u200b ") == "Hello world"


def test_utf8_bytes_accepted():
    assert validate_message("आपका खाता बंद".encode("utf-8")) == "आपका खाता बंद"


def test_hindi_and_rupee_symbol_preserved():
    msg = "आपका खाता बंद हो जाएगा ₹500 जमा करें"
    assert validate_message(msg) == msg


def test_fullwidth_lookalikes_normalised():
    # full-width letters are a common filter-evasion trick
    assert validate_message("ＫＹＣ update") == "KYC update"


def test_max_length_boundary_ok():
    assert len(validate_message("a" * 5000)) == 5000


# ------------------------------------------------------------ entity validation
def test_entities_not_in_text_are_dropped():
    fake = Entities(urls=["http://evil.xyz/login"], domains=["evil.xyz"])
    clean, problems = validate_entities("nothing here", fake)
    assert clean.urls == [] and clean.domains == []
    assert any("not found" in p for p in problems)


def test_malformed_entities_are_dropped_not_raised():
    fake = Entities(urls=["http://"], phones=["12345", "9876543210"], upi_ids=["not an upi"])
    clean, problems = validate_entities("call 9876543210 http://", fake)
    assert clean.phones == ["9876543210"]
    assert clean.urls == [] and clean.upi_ids == []
    assert len(problems) >= 3


def test_real_extraction_passes_validation_untouched():
    text = "Pay at http://sbi-kyc-update.xyz/login or call +91 98765 43210, UPI a.b@ybl"
    ents = extract_entities(text)
    clean, problems = validate_entities(text, ents)
    assert problems == []
    assert clean.to_dict() == ents.to_dict()


# ------------------------------------------------------------ result validation
def _ok(**kw):
    base = dict(verdict=Verdict.SCAM, score=90.0, confidence=0.8, reasons=["x"], entities=Entities())
    base.update(kw)
    return AnalysisResult(**base)


def test_valid_result_passes():
    assert validate_result(_ok()) == []


@pytest.mark.parametrize("kw,fragment", [
    ({"score": 150.0}, "score out of range"),
    ({"score": float("nan")}, "score out of range"),
    ({"confidence": 1.5}, "confidence out of range"),
    ({"verdict": Verdict.SAFE, "score": 90.0}, "inconsistent"),
    ({"reasons": []}, "no reasons"),
    ({"needs_review": True}, "review_reasons"),
    ({"verdict": "SCAM"}, "not a Verdict"),
])
def test_invalid_results_detected(kw, fragment):
    assert any(fragment in p for p in validate_result(_ok(**kw)))
