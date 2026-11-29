BEGIN;

CREATE TABLE outbox_events (
    event_id uuid PRIMARY KEY,
    event_source text NOT NULL,
    event_type text NOT NULL,
    topic text NOT NULL,
    partition_key text NOT NULL,
    body jsonb NOT NULL CHECK (jsonb_typeof(body) = 'object'),
    created_at timestamptz NOT NULL DEFAULT transaction_timestamp(),
    available_at timestamptz NOT NULL DEFAULT transaction_timestamp(),
    attempt_count integer NOT NULL DEFAULT 0,
    max_attempts integer NOT NULL DEFAULT 10 CHECK (max_attempts > 0),
    lease_token uuid,
    lease_expires_at timestamptz,
    published_at timestamptz,
    failed_at timestamptz,
    last_error_code text,
    CHECK (attempt_count BETWEEN 0 AND max_attempts),
    CHECK ((lease_token IS NULL) = (lease_expires_at IS NULL)),
    CHECK (num_nonnulls(published_at, failed_at) <= 1),
    CHECK (lease_token IS NULL OR num_nonnulls(published_at, failed_at) = 0),
    CHECK (body ->> 'id' IS NOT DISTINCT FROM event_id::text),
    CHECK (body ->> 'source' IS NOT DISTINCT FROM event_source),
    CHECK (body ->> 'type' IS NOT DISTINCT FROM event_type)
);

CREATE INDEX outbox_events_pending_idx
    ON outbox_events (available_at, created_at, event_id)
    WHERE published_at IS NULL AND failed_at IS NULL;

CREATE TABLE inbox_messages (
    subscription text NOT NULL,
    event_source text NOT NULL,
    event_id text NOT NULL,
    processed_at timestamptz NOT NULL DEFAULT transaction_timestamp(),
    PRIMARY KEY (subscription, event_source, event_id)
);

CREATE INDEX inbox_messages_retention_idx ON inbox_messages (processed_at);

CREATE TABLE inbox_operations (
    subscription text NOT NULL,
    operation_scope text NOT NULL,
    operation_id text NOT NULL,
    processed_at timestamptz NOT NULL DEFAULT transaction_timestamp(),
    PRIMARY KEY (subscription, operation_scope, operation_id)
);

CREATE INDEX inbox_operations_retention_idx ON inbox_operations (processed_at);

CREATE TABLE idempotency_keys (
    tenant_id uuid NOT NULL,
    principal_id text NOT NULL,
    operation text NOT NULL,
    idempotency_key text NOT NULL CHECK (idempotency_key ~ '^[A-Za-z0-9._~-]{1,128}$'),
    request_hash bytea NOT NULL CHECK (octet_length(request_hash) = 32),
    response_status integer CHECK (response_status BETWEEN 200 AND 599),
    response_body jsonb,
    response_headers jsonb NOT NULL DEFAULT '{}'::jsonb
        CHECK (jsonb_typeof(response_headers) = 'object'),
    created_at timestamptz NOT NULL DEFAULT transaction_timestamp(),
    expires_at timestamptz NOT NULL CHECK (expires_at > created_at),
    PRIMARY KEY (tenant_id, principal_id, operation, idempotency_key)
);

CREATE INDEX idempotency_keys_retention_idx
    ON idempotency_keys (expires_at)
    WHERE response_status IS NOT NULL;

CREATE TABLE audit_logs (
    audit_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    actor_id text NOT NULL,
    action text NOT NULL,
    resource_type text NOT NULL,
    resource_id text NOT NULL,
    outcome text NOT NULL,
    correlation_id text NOT NULL,
    occurred_at timestamptz NOT NULL DEFAULT transaction_timestamp(),
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb
        CHECK (jsonb_typeof(metadata) = 'object')
);

CREATE INDEX audit_logs_tenant_occurred_idx
    ON audit_logs (tenant_id, occurred_at DESC, audit_id DESC);

COMMIT;
