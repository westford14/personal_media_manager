-- +goose Up
CREATE TYPE media_item_enum AS ENUM ('movie', 'book', 'album', 'track');

CREATE TABLE media_items (
    id UUID PRIMARY KEY,
    workspace_id UUID NOT NULL REFERENCES workspaces(id),
    media_type media_item_enum NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    created_by UUID NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ DEFAULT NULL,
    UNIQUE (workspace_id, id)
);

-- +goose Down
DROP TABLE IF EXISTS media_items;

DROP TYPE media_item_enum;
