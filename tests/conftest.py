import json
import os
import sys

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)

from scamshield.config import Config
from scamshield.intel import LocalBlocklistSource, ThreatIntelAggregator
from scamshield.llm import LLMClassifier
from scamshield.mocks import MockIntelSource, MockLLM
from scamshield.pipeline import ScamAnalyzer
from scamshield.review_queue import ReviewQueue

DATA = os.path.join(ROOT, "tests", "data", "labeled_messages.json")
BLOCKLIST = os.path.join(ROOT, "data", "blocklist.txt")


@pytest.fixture(scope="session")
def labeled():
    with open(DATA, encoding="utf-8") as f:
        return json.load(f)


@pytest.fixture
def cfg():
    return Config(retry_base_delay_s=0.0, llm_timeout_s=1.0)


@pytest.fixture
def sleeps():
    """Records delays instead of actually sleeping."""
    return []


@pytest.fixture
def make_analyzer(cfg, sleeps):
    def _make(sources=None, llm_client="default", queue=None, config=None):
        c = config or cfg
        if sources is None:
            sources = [LocalBlocklistSource.from_file(BLOCKLIST), MockIntelSource("mock_clean")]
        intel = ThreatIntelAggregator(sources, c, sleep=sleeps.append) if sources else None
        client = MockLLM() if llm_client == "default" else llm_client
        llm = LLMClassifier(client, c, sleep=sleeps.append) if client else None
        return ScamAnalyzer(intel, llm, queue, c)
    return _make


@pytest.fixture
def analyzer(make_analyzer):
    return make_analyzer()


@pytest.fixture
def queue():
    return ReviewQueue()
