-- +goose Up
CREATE TABLE media_tags (
    media_item_id UUID NOT NULL REFERENCES media_items(id) ON DELETE CASCADE,
    tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    PRIMARY KEY (media_item_id, tag_id)
);

-- +goose Down
DROP TABLE IF EXISTS media_tags;
