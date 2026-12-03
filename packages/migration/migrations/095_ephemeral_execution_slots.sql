-- A runtime profile may allow more than one in-flight execution per workspace
-- (maxConcurrentExecutions). Each in-flight execution holds one numbered slot
-- below that limit, and the unique index keeps two executions out of the same
-- slot. Existing rows take slot 0, so images that do not write a slot keep the
-- previous guardrail of one in-flight execution per workspace and profile.

ALTER TABLE frontend.ephemeral_execution
    ADD COLUMN IF NOT EXISTS slot SMALLINT NOT NULL DEFAULT 0;

ALTER TABLE frontend.ephemeral_execution
    DROP CONSTRAINT IF EXISTS ephemeral_execution_slot_check;
ALTER TABLE frontend.ephemeral_execution
    ADD CONSTRAINT ephemeral_execution_slot_check CHECK (slot >= 0);

CREATE UNIQUE INDEX IF NOT EXISTS ephemeral_execution_workspace_profile_slot_active_unique
    ON frontend.ephemeral_execution(workspace_id, runtime_profile, slot)
    WHERE status IN ('provisioning', 'running');

DROP INDEX IF EXISTS frontend.ephemeral_execution_workspace_profile_active_unique;
