-- Resume Next uploads through a private PostgreSQL large object. The completed
-- file is still written to the shared storage_file table as BYTEA.
CREATE TABLE IF NOT EXISTS frontend.storage_file_upload (
    id UUID PRIMARY KEY,
    workspace_id UUID NOT NULL REFERENCES public.workspace(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public."user"(id) ON DELETE CASCADE,
    api_key_id UUID,
    filename VARCHAR(255) NOT NULL,
    content_type VARCHAR(255) NOT NULL,
    metadata JSONB,
    size BIGINT NOT NULL CHECK (size BETWEEN 0 AND 1065353216),
    received_bytes BIGINT NOT NULL DEFAULT 0 CHECK (received_bytes BETWEEN 0 AND size),
    large_object_oid OID UNIQUE,
    file_id UUID,
    file_created_at TIMESTAMPTZ,
    expires_at TIMESTAMPTZ NOT NULL,
    CHECK (
        (large_object_oid IS NOT NULL AND file_id IS NULL AND file_created_at IS NULL)
        OR
        (large_object_oid IS NULL AND file_id IS NOT NULL AND file_created_at IS NOT NULL
            AND received_bytes = size)
    )
);

CREATE INDEX IF NOT EXISTS storage_file_upload_expiry
    ON frontend.storage_file_upload (expires_at, id);
CREATE INDEX IF NOT EXISTS storage_file_upload_workspace
    ON frontend.storage_file_upload (workspace_id);
CREATE INDEX IF NOT EXISTS storage_file_upload_user
    ON frontend.storage_file_upload (user_id);

-- Aborts, expiry and foreign-key cascades all release the large object in the
-- same transaction as the session deletion. Complete clears the OID itself.
CREATE OR REPLACE FUNCTION frontend.unlink_storage_file_upload_object() RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    IF OLD.large_object_oid IS NOT NULL AND EXISTS (
        SELECT 1 FROM pg_catalog.pg_largeobject_metadata WHERE oid = OLD.large_object_oid
    ) THEN
        PERFORM pg_catalog.lo_unlink(OLD.large_object_oid);
    END IF;
    RETURN OLD;
END;
$$;

DROP TRIGGER IF EXISTS storage_file_upload_unlink_object ON frontend.storage_file_upload;
CREATE TRIGGER storage_file_upload_unlink_object
    AFTER DELETE ON frontend.storage_file_upload
    FOR EACH ROW EXECUTE FUNCTION frontend.unlink_storage_file_upload_object();
