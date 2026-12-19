"""Demo: one message per verdict, one case in the human review queue, plus outage fallbacks.

    python demo/run_demo.py
"""
import os, sys, textwrap

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from scamshield.config import Config
from scamshield.errors import RateLimitError, SourceUnavailableError
from scamshield.intel import LocalBlocklistSource, ThreatIntelAggregator
from scamshield.llm import LLMClassifier
from scamshield.mocks import MockIntelSource, MockLLM
from scamshield.pipeline import ScamAnalyzer
from scamshield.review_queue import ReviewQueue

BLOCKLIST = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "data", "blocklist.txt")
CFG = Config(retry_base_delay_s=0.0, llm_timeout_s=0.3, llm_attempts=1)
nosleep = lambda s: None


def build(sources, llm_client, queue):
    return ScamAnalyzer(ThreatIntelAggregator(sources, CFG, sleep=nosleep),
                        LLMClassifier(llm_client, CFG, sleep=nosleep), queue, CFG)


def show(title, msg, r):
    print("=" * 78)
    print(title)
    print(textwrap.fill("MESSAGE: " + msg, 78, subsequent_indent="         "))
    print(f"VERDICT: {r.verdict.value}   score={r.score}   confidence={r.confidence}"
          f"   needs_review={r.needs_review}   degraded={r.degraded}")
    for x in r.reasons[:5]:
        print("  - " + x)
    if r.entities.domains or r.entities.phones or r.entities.upi_ids:
        print(f"  entities: domains={r.entities.domains} phones={r.entities.phones} upi={r.entities.upi_ids}")
    for x in r.review_reasons:
        print("  [review] " + x)
    for x in r.warnings:
        print("  [warning] " + x)
    print()


def main():
    queue = ReviewQueue()
    normal = [LocalBlocklistSource.from_file(BLOCKLIST), MockIntelSource("safebrowsing_mock")]
    a = build(normal, MockLLM(), queue)

    # ---- one of each verdict ------------------------------------------------
    m = "Hi, this is Dr. Rao's clinic. Your appointment is confirmed for tomorrow 5 PM. Reply 1 to confirm."
    show("1) SAFE - legitimate appointment reminder", m, a.analyze(m))

    m = "Your courier could not be delivered as the address is incomplete. Update address: https://trackmyparcel-india.com/update"
    show("2) SUSPICIOUS - courier 'update address' link", m, a.analyze(m))

    m = "Dear customer, your SBI account will be blocked today. Update KYC immediately: http://sbi-kyc-update.xyz/login"
    show("3) SCAM - bank KYC phishing (domain also on blocklist)", m, a.analyze(m))

    # ---- one case that lands in the human review queue ----------------------
    contested = [MockIntelSource("virustotal_mock", malicious=["quick-help.top"]), MockIntelSource("safebrowsing_mock")]
    b = build(contested, MockLLM(), queue)
    m = "Your Paytm KYC expires soon. Re-verify now: https://quick-help.top/kyc"
    r = b.analyze(m)
    show("4) HUMAN REVIEW - threat-intel sources disagree about the link", m, r)
    item = queue.list("pending")[0]
    print(f"   Review queue now holds {len(queue.list('pending'))} pending item (id={item.item_id}).")
    done = queue.resolve(item.item_id, "SCAM", reviewer="priya", notes="Confirmed lookalike Paytm page")
    print(f"   Reviewer '{done.reviewer}' resolved it as {done.final_verdict}; pending now {len(queue.list('pending'))}.\n")

    # ---- resilience extras ---------------------------------------------------
    m = "Your Flipkart refund of Rs 4,999 is pending. Enter your UPI PIN here: http://new-refund-help.top/upi"
    outage = [MockIntelSource("virustotal_mock", always_fail=RateLimitError("429", retry_after=600)),
              MockIntelSource("safebrowsing_mock", always_fail=SourceUnavailableError("503"))]
    show("5) FALLBACK - every threat-intel source down (rate limit + outage)", m,
         build(outage, MockLLM(), queue).analyze(m))

    show("6) FALLBACK - LLM timeout (slow model); rules + intel still decide", m,
         build(normal, MockLLM(delay=1.0), queue).analyze(m))

    print("=" * 78)
    for bad in ("", "   ", None, 12345):
        try:
            a.analyze(bad)
        except Exception as exc:
            print(f"7) INVALID INPUT {bad!r:>8} -> {type(exc).__name__}({exc.code}): {exc}")


if __name__ == "__main__":
    main()
