-- +goose Up
CREATE TABLE albums (
    media_item_id UUID PRIMARY KEY REFERENCES media_items(id) ON DELETE CASCADE,
    release_year INTEGER
);

-- +goose Down
DROP TABLE IF EXISTS albums;
