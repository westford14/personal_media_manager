-- +goose Up
ALTER TABLE movies
    ADD CONSTRAINT chk_movies_release_year
    CHECK (release_year IS NULL OR release_year BETWEEN 1888 AND 2200);

ALTER TABLE books
    ADD CONSTRAINT chk_books_publication_year
    CHECK (
        publication_year IS NULL
        OR publication_year BETWEEN 1 AND 2200
    );

ALTER TABLE tracks
    ADD CONSTRAINT chk_tracks_duration
    CHECK (duration_seconds IS NULL OR duration_seconds > 0);

ALTER TABLE tracks
    ADD CONSTRAINT chk_tracks_track_number
    CHECK (track_number IS NULL OR track_number > 0);

ALTER TABLE media_items
    ADD CONSTRAINT chk_media_items_title_not_blank
    CHECK (length(trim(title)) > 0);

ALTER TABLE workspaces
    ADD CONSTRAINT chk_workspaces_name_not_blank
    CHECK (length(trim(name)) > 0);

ALTER TABLE artists
    ADD CONSTRAINT chk_artists_name_not_blank
    CHECK (length(trim(name)) > 0);

ALTER TABLE lists
    ADD CONSTRAINT chk_lists_name_not_blank
    CHECK (length(trim(name)) > 0);

ALTER TABLE discoveries
    ADD CONSTRAINT chk_discoveries_reference_url
    CHECK (
        reference_url IS NULL
        OR reference_url ~* '^https?://'
    );

ALTER TABLE sources
    ADD CONSTRAINT chk_sources_url
    CHECK (
        url IS NULL
        OR url ~* '^https?://'
    );

ALTER TABLE sources
    ADD CONSTRAINT chk_sources_name_not_blank
    CHECK (length(trim(name)) > 0);

ALTER TABLE tags
    ADD CONSTRAINT chk_tags_name_not_blank
    CHECK (length(trim(name)) > 0);

ALTER TABLE users
    ADD CONSTRAINT chk_user_display_name_not_blank
    CHECK (length(trim(display_name)) > 0);

ALTER TABLE notes
    ADD CONSTRAINT chk_notes_body_not_blank
    CHECK (length(trim(body)) > 0);

ALTER TABLE activities
    ADD CONSTRAINT chk_activities_type_not_blank
    CHECK (length(trim(activity_type)) > 0);

-- +goose Down
ALTER TABLE movies DROP CONSTRAINT chk_movies_release_year;

ALTER TABLE books DROP CONSTRAINT chk_books_publication_year;

ALTER TABLE tracks DROP CONSTRAINT chk_tracks_duration;

ALTER TABLE tracks DROP CONSTRAINT chk_tracks_track_number;

ALTER TABLE media_items DROP CONSTRAINT chk_media_items_title_not_blank;

ALTER TABLE workspaces DROP CONSTRAINT chk_workspaces_name_not_blank;

ALTER TABLE artists DROP CONSTRAINT chk_artists_name_not_blank;

ALTER TABLE lists DROP CONSTRAINT chk_lists_name_not_blank;

ALTER TABLE discoveries DROP CONSTRAINT chk_discoveries_reference_url;

ALTER TABLE sources DROP CONSTRAINT chk_sources_url;

ALTER TABLE sources DROP CONSTRAINT chk_sources_name_not_blank;

ALTER TABLE tags DROP CONSTRAINT chk_tags_name_not_blank;

ALTER TABLE users DROP CONSTRAINT chk_user_display_name_not_blank;

ALTER TABLE notes DROP CONSTRAINT chk_notes_body_not_blank;

ALTER TABLE activities DROP CONSTRAINT chk_activities_type_not_blank;
