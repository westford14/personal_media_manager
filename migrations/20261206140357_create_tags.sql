-- +goose Up
CREATE TABLE tags (
    id UUID PRIMARY KEY,
    workspace_id UUID NOT NULL REFERENCES workspaces(id),
    name TEXT NOT NULL,
    created_by UUID NOT NULL REFERENCES users(id),
    UNIQUE (workspace_id, name)
);

-- +goose Down
DROP TABLE IF EXISTS tags;
