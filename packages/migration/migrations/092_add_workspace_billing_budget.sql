-- Full and Next share each workspace's rolling billing request budgets.
CREATE TABLE IF NOT EXISTS frontend.workspace_billing_budget (
    workspace_id UUID NOT NULL REFERENCES public.workspace(id) ON DELETE CASCADE,
    kind TEXT NOT NULL CHECK (kind IN ('read', 'stripe', 'support')),
    attempted_at TIMESTAMPTZ[] NOT NULL CHECK (cardinality(attempted_at) <= 20),
    PRIMARY KEY (workspace_id, kind)
);
