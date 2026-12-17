-- Kafka messaging operational tables (Outbox, idempotency, DLQ archive)
-- Hibernate ddl-auto=update 사용 시 자동 생성되지만, 운영 환경에서는 이 스크립트로 명시적 관리를 권장합니다.

CREATE TABLE IF NOT EXISTS outbox_events (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    event_id VARCHAR(64) NOT NULL,
    topic VARCHAR(120) NOT NULL,
    partition_key VARCHAR(64) NOT NULL,
    event_type VARCHAR(64) NOT NULL,
    payload TEXT NOT NULL,
    status VARCHAR(20) NOT NULL,
    retry_count INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL,
    published_at DATETIME NULL,
    last_error VARCHAR(1000) NULL,
    UNIQUE KEY uk_outbox_event_id (event_id),
    KEY idx_outbox_status_created (status, created_at)
);

CREATE TABLE IF NOT EXISTS processed_events (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    event_id VARCHAR(64) NOT NULL,
    consumer_name VARCHAR(80) NOT NULL,
    processed_at DATETIME NOT NULL,
    UNIQUE KEY uk_processed_event_consumer (event_id, consumer_name)
);

CREATE TABLE IF NOT EXISTS dlq_events (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_topic VARCHAR(120) NOT NULL,
    partition_num INT NOT NULL,
    record_offset BIGINT NOT NULL,
    record_key VARCHAR(64) NULL,
    payload TEXT NOT NULL,
    error_message VARCHAR(2000) NULL,
    status VARCHAR(20) NOT NULL,
    received_at DATETIME NOT NULL,
    replayed_at DATETIME NULL,
    KEY idx_dlq_topic_received (source_topic, received_at),
    KEY idx_dlq_status (status)
);
