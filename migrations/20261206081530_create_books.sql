-- +goose Up
CREATE TABLE books (
    media_item_id UUID PRIMARY KEY REFERENCES media_items(id) ON DELETE CASCADE,
    isbn TEXT,
    publisher TEXT,
    publication_year INTEGER,
    author TEXT,
    title TEXT
);

-- +goose Down
DROP TABLE IF EXISTS books;