
import json

from threat_intel import check_all_sources

test_urls = ["https://example.com"]

result = check_all_sources(
    test_urls,
    sender_domain="example.com"
)

print(json.dumps(result, indent=4))
