-- +goose Up
CREATE TABLE tracks (
    media_item_id UUID PRIMARY KEY REFERENCES media_items(id) ON DELETE CASCADE,
    album_id UUID REFERENCES media_items(id),
    duration_seconds INTEGER,
    track_number INTEGER
);

-- +goose Down
DROP TABLE IF EXISTS tracks;
