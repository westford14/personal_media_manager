-- +goose Up
CREATE TABLE movies (
    media_item_id UUID PRIMARY KEY REFERENCES media_items(id) ON DELETE CASCADE,
    tmdb_id TEXT,
    release_year INTEGER,
    runtime_minutes INTEGER CHECK (runtime_minutes IS NULL OR runtime_minutes > 0),
    director TEXT
);

-- +goose Down
DROP TABLE IF EXISTS movies;
