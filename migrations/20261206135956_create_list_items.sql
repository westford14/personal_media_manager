-- +goose Up
CREATE TABLE list_items (
    list_id UUID NOT NULL REFERENCES lists(id) ON DELETE CASCADE,
    media_item_id UUID NOT NULL REFERENCES media_items(id) ON DELETE CASCADE,
    added_by UUID NOT NULL REFERENCES users(id),
    added_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    position INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (list_id, media_item_id)
);

-- +goose Down
DROP TABLE IF EXISTS list_items;
