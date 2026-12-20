from dataclasses import dataclass


@dataclass
class Config:
    # input limits
    max_message_len: int = 5000
    # verdict thresholds on the 0-100 risk score
    suspicious_threshold: float = 30.0
    scam_threshold: float = 70.0
    # human-review triggers
    boundary_margin: float = 5.0
    review_confidence_threshold: float = 0.6
    # blending
    llm_weight: float = 0.3
    # resilience
    llm_timeout_s: float = 8.0
    llm_attempts: int = 2
    intel_attempts: int = 3
    retry_base_delay_s: float = 0.5
    retry_max_delay_s: float = 8.0
    max_rate_limit_wait_s: float = 5.0
    breaker_failures: int = 5
    breaker_cooldown_s: float = 30.0
