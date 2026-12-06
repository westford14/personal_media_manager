-- +goose Up
CREATE TABLE statuses (
    id UUID PRIMARY KEY,
    workspace_id UUID NOT NULL REFERENCES workspaces(id),
    media_type TEXT NOT NULL
        CHECK (media_type IN ('movie', 'book', 'album', 'track')),
    name TEXT NOT NULL,
    color TEXT,
    position INTEGER NOT NULL DEFAULT 0,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    is_terminal BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE (workspace_id, id)
);

-- +goose Down
DROP TABLE IF EXISTS statuses;