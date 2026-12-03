-- Worker-native one-shot runs retain their owner and the exact admitted task definition.
-- Keep these separate from the Full frontend's synchronous execution records.
CREATE TABLE IF NOT EXISTS frontend.ephemeral_execution_runtime (
    id UUID PRIMARY KEY,
    workspace_id UUID NOT NULL REFERENCES public.workspace(id) ON DELETE RESTRICT,
    user_id UUID NOT NULL,
    api_key_id UUID NOT NULL,
    runtime_profile TEXT NOT NULL,
    profile_snapshot JSONB NOT NULL,
    idempotency_key_digest TEXT NOT NULL CHECK (idempotency_key_digest ~ '^[a-f0-9]{64}$'),
    request_fingerprint TEXT NOT NULL CHECK (request_fingerprint ~ '^[a-f0-9]{64}$'),
    sealed_request TEXT NOT NULL,
    provider_execution_id TEXT UNIQUE,
    status TEXT NOT NULL DEFAULT 'provisioning' CHECK (
        status IN ('provisioning', 'running', 'succeeded', 'failed', 'cancelled')
    ),
    exit_code INTEGER,
    failure_code TEXT CHECK (failure_code IS NULL OR failure_code IN (
        'launch_rejected', 'launch_unresolved', 'deadline_exceeded', 'runtime_failed'
    )),
    cancel_requested_at TIMESTAMPTZ,
    started_at TIMESTAMPTZ,
    finished_at TIMESTAMPTZ,
    lease_id UUID,
    lease_until TIMESTAMPTZ,
    next_action_at TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    deadline_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (workspace_id, user_id, api_key_id, idempotency_key_digest),
    CHECK ((lease_id IS NULL) = (lease_until IS NULL)),
    CHECK ((finished_at IS NULL) = (status IN ('provisioning', 'running'))),
    CHECK (failure_code IS NULL OR status = 'failed')
);

CREATE INDEX IF NOT EXISTS ephemeral_execution_runtime_due
    ON frontend.ephemeral_execution_runtime (workspace_id, next_action_at, id)
    WHERE finished_at IS NULL;

-- Terminal E-04 receipts keep the original API key, job ID, and replay proof.
CREATE TABLE IF NOT EXISTS frontend.ephemeral_execution_archive (
    id UUID PRIMARY KEY,
    workspace_id UUID NOT NULL REFERENCES public.workspace(id) ON DELETE RESTRICT,
    user_id UUID NOT NULL,
    api_key_id UUID NOT NULL,
    runtime_profile TEXT NOT NULL,
    execution_definition TEXT NOT NULL,
    provider_kind TEXT NOT NULL CHECK (provider_kind IN ('fargate', 'vps')),
    max_execution_seconds INTEGER NOT NULL CHECK (max_execution_seconds BETWEEN 30 AND 3600),
    idempotency_key_digest TEXT NOT NULL CHECK (idempotency_key_digest ~ '^[a-f0-9]{64}$'),
    request_fingerprint TEXT NOT NULL CHECK (request_fingerprint ~ '^[a-f0-9]{64}$'),
    status TEXT NOT NULL CHECK (status IN ('succeeded', 'failed', 'cancelled')),
    exit_code INTEGER,
    failure_code TEXT CHECK (failure_code IS NULL OR failure_code IN (
        'launch_rejected', 'launch_unresolved', 'deadline_exceeded', 'runtime_failed'
    )),
    started_at TIMESTAMPTZ,
    finished_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    UNIQUE (workspace_id, user_id, api_key_id, idempotency_key_digest),
    CHECK (failure_code IS NULL OR status = 'failed')
);
