-- +goose Up
CREATE TABLE movies (
    media_item_id UUID PRIMARY KEY REFERENCES media_items(id) ON DELETE CASCADE,
    tmdb_id TEXT,
    release year INTEGER,
    runtime_minutes INTEGER,
    director TEXT
);

-- +goose Down
DROP TABLE IF EXISTS movies;
