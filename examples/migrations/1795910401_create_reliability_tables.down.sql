BEGIN;

DROP TABLE audit_logs;
DROP TABLE idempotency_keys;
DROP TABLE inbox_operations;
DROP TABLE inbox_messages;
DROP TABLE outbox_events;

COMMIT;
