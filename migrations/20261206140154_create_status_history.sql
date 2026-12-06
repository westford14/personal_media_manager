-- +goose Up
CREATE TABLE status_history (
    id UUID PRIMARY KEY,
    workspace_id UUID NOT NULL REFERENCES workspaces(id),
    media_item_id UUID NOT NULL REFERENCES media_items(id),
    user_id UUID NOT NULL REFERENCES users(id),
    old_status_id UUID REFERENCES statuses(id),
    new_status_id UUID NOT NULL REFERENCES statuses(id),
    changed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- +goose Down
DROP TABLE IF EXISTS status_history;
