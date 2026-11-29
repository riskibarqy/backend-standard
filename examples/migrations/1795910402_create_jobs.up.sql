BEGIN;

CREATE TABLE jobs (
    job_id uuid PRIMARY KEY,
    job_type text NOT NULL,
    scope_key text NOT NULL,
    schedule_key text,
    scheduled_for timestamptz NOT NULL,
    payload_version integer NOT NULL CHECK (payload_version > 0),
    payload jsonb NOT NULL CHECK (jsonb_typeof(payload) = 'object'),
    available_at timestamptz NOT NULL,
    attempt_count integer NOT NULL DEFAULT 0,
    max_attempts integer NOT NULL CHECK (max_attempts > 0),
    lease_token uuid,
    lease_expires_at timestamptz,
    succeeded_at timestamptz,
    failed_at timestamptz,
    last_error_code text,
    CHECK (attempt_count BETWEEN 0 AND max_attempts),
    CHECK ((lease_token IS NULL) = (lease_expires_at IS NULL)),
    CHECK (num_nonnulls(succeeded_at, failed_at) <= 1),
    CHECK (lease_token IS NULL OR num_nonnulls(succeeded_at, failed_at) = 0)
);

CREATE UNIQUE INDEX jobs_schedule_idx
    ON jobs (job_type, scope_key, schedule_key)
    WHERE schedule_key IS NOT NULL;

CREATE INDEX jobs_pending_idx
    ON jobs (available_at, scheduled_for, job_id)
    WHERE succeeded_at IS NULL AND failed_at IS NULL;

COMMIT;
