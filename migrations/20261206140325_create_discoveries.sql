-- +goose Up
CREATE TABLE discoveries (
    id UUID PRIMARY KEY,
    workspace_id UUID NOT NULL REFERENCES workspaces(id),
    media_item_id UUID NOT NULL REFERENCES media_items(id),
    source_id UUID REFERENCES sources(id),
    discovered_by UUID NOT NULL REFERENCES users(id),
    discovered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    reference_url TEXT,
    context TEXT,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ DEFAULT NULL,
);

-- +goose Down
DROP TABLE IF EXISTS discoveries;
