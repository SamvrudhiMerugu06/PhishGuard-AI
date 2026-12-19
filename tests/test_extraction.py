import pytest

from scamshield.extractors import extract_entities, host_of, is_official


def test_labeled_set_entities_match(labeled):
    """Every labeled message that declares expected entities must extract exactly those."""
    checked = 0
    for d in labeled:
        e = extract_entities(d["text"])
        if "expected_domains" in d:
            assert e.domains == d["expected_domains"], d["id"]
            checked += 1
        if "expected_phones" in d:
            assert e.phones == d["expected_phones"], d["id"]
        if "expected_upi_ids" in d:
            assert e.upi_ids == d["expected_upi_ids"], d["id"]
        if "expected_amounts" in d:
            assert e.amounts == d["expected_amounts"], d["id"]
    assert checked >= 8


@pytest.mark.parametrize("text,expected", [
    ("click http://a-b.xyz/x?y=1.", ["http://a-b.xyz/x?y=1"]),
    ("(https://example.com/path)", ["https://example.com/path"]),
    ("visit www.example.in now", ["www.example.in"]),
    ("short: bit.ly/abc123!", ["bit.ly/abc123"]),
    ("no link here, e.g. Dr. Rao", []),
    ("price Rs.500 only", []),
])
def test_url_extraction(text, expected):
    assert extract_entities(text).urls == expected


def test_email_is_not_mistaken_for_url_or_upi():
    e = extract_entities("write to help.desk@gmail.com for support")
    assert e.emails == ["help.desk@gmail.com"]
    assert e.urls == [] and e.upi_ids == []


def test_upi_is_not_mistaken_for_email():
    e = extract_entities("send to rahul99@okaxis and ravi.k@paytm.")
    assert e.upi_ids == ["rahul99@okaxis", "ravi.k@paytm"]
    assert e.emails == []


@pytest.mark.parametrize("text,phone", [
    ("call 9876543210", "9876543210"),
    ("call +91 98765 43210", "9876543210"),
    ("call +91-9876543210", "9876543210"),
    ("call 919876543210", "9876543210"),
    ("call 98765-43210", "9876543210"),
])
def test_indian_phone_formats_normalised(text, phone):
    assert extract_entities(text).phones == [phone]


@pytest.mark.parametrize("text", [
    "toll free 1800 202 6161",       # not a mobile number
    "order 408-1234567-1234567",
    "account 12345678901234",        # longer digit run, not a phone
    "otp 123456",
])
def test_non_phones_ignored(text):
    assert extract_entities(text).phones == []


def test_amounts():
    e = extract_entities("Rs 4,999 then ₹250.50 then INR 100 and 500 rupees")
    assert e.amounts == [4999.0, 250.5, 100.0, 500.0]


def test_duplicates_removed_order_kept():
    e = extract_entities("http://a.xyz http://a.xyz call 9876543210 9876543210")
    assert e.urls == ["http://a.xyz"] and e.phones == ["9876543210"]


def test_host_of_handles_garbage():
    assert host_of("http://[bad") == ""
    assert host_of("bit.ly/x") == "bit.ly"
    assert host_of("HTTP://WWW.Example.COM:8080/a") == "www.example.com"


@pytest.mark.parametrize("host,official", [
    ("amazon.in", True), ("www.amazon.in", True), ("pay.sbi.co.in", True), ("x.gov.in", True),
    ("amazon.in.evil.top", False), ("fakeamazon.in", False), ("sbi-kyc-update.xyz", False),
])
def test_official_domain_matching_is_suffix_safe(host, official):
    assert is_official(host) is official
