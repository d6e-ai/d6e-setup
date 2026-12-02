-- Full and Next share the paid reporting budget and one in-flight breakdown per period.
CREATE TABLE IF NOT EXISTS frontend.workspace_usage_breakdown (
    id UUID PRIMARY KEY,
    workspace_id UUID NOT NULL REFERENCES public.workspace(id) ON DELETE CASCADE,
    from_day DATE NOT NULL,
    to_day DATE NOT NULL,
    started_at TIMESTAMPTZ NOT NULL,
    finished_at TIMESTAMPTZ,
    detail JSONB,
    error_code TEXT,
    CHECK (from_day <= to_day),
    CHECK (
        (finished_at IS NULL AND detail IS NULL AND error_code IS NULL)
        OR (finished_at IS NOT NULL AND ((detail IS NULL) <> (error_code IS NULL)))
    )
);
CREATE INDEX IF NOT EXISTS workspace_usage_breakdown_budget_idx
    ON frontend.workspace_usage_breakdown (workspace_id, started_at);
CREATE INDEX IF NOT EXISTS workspace_usage_breakdown_cleanup_idx
    ON frontend.workspace_usage_breakdown (started_at);

-- A successful background credit pull cools down this workspace across Full and Next.
CREATE TABLE IF NOT EXISTS frontend.workspace_usage_pull (
    workspace_id UUID PRIMARY KEY REFERENCES public.workspace(id) ON DELETE CASCADE,
    last_success_at TIMESTAMPTZ,
    claim_id UUID,
    claim_until TIMESTAMPTZ,
    CHECK ((claim_id IS NULL) = (claim_until IS NULL))
);
