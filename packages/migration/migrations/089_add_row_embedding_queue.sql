-- Durable handoff from SQL writes to the native row embedding runner.
ALTER TABLE embedding_config
    ADD COLUMN IF NOT EXISTS row_embedding_queued_id UUID,
    ADD COLUMN IF NOT EXISTS row_embedding_queued_at TIMESTAMPTZ,
    ADD COLUMN IF NOT EXISTS row_embedding_regenerate BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS row_embedding_claim_id UUID;

CREATE INDEX IF NOT EXISTS idx_embedding_config_row_embedding_queue
    ON embedding_config (row_embedding_queued_at, id)
    WHERE row_embedding_queued_id IS NOT NULL;
