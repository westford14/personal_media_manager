-- +goose Up
CREATE TABLE media_statuses (
    workspace_id UUID NOT NULL REFERENCES workspaces(id),
    media_item_id UUID NOT NULL REFERENCES media_items(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id),
    status_id UUID NOT NULL REFERENCES statuses(id),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (media_item_id, user_id)
);

-- +goose Down
DROP TABLE IF EXISTS media_statuses;
