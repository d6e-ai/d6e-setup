-- Persist manual syncs independently of periodic scheduling and process restarts.
ALTER TABLE frontend.drive_sync_config
    ADD COLUMN IF NOT EXISTS sync_request_generation bigint NOT NULL DEFAULT 0
        CHECK (sync_request_generation >= 0),
    ADD COLUMN IF NOT EXISTS sync_completed_generation bigint NOT NULL DEFAULT 0
        CHECK (sync_completed_generation BETWEEN 0 AND sync_request_generation);
