-- Durable handoff from workspace file upload to the native embedding runner.
ALTER TABLE storage_file
    ADD COLUMN IF NOT EXISTS auto_embed_requested_at TIMESTAMPTZ,
    ADD COLUMN IF NOT EXISTS auto_embed_claim_id UUID,
    ADD COLUMN IF NOT EXISTS auto_embed_claim_until TIMESTAMPTZ;

CREATE INDEX IF NOT EXISTS idx_storage_file_auto_embedding
    ON storage_file (auto_embed_requested_at, id)
    WHERE auto_embed_requested_at IS NOT NULL AND deleted_at IS NULL;
