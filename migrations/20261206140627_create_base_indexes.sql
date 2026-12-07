-- +goose Up

CREATE INDEX idx_media_workspace_type
    ON media_items (workspace_id, media_type);

CREATE INDEX idx_media_workspace_title
    ON media_items (workspace_id, title);

CREATE INDEX idx_discoveries_media_date
    ON discoveries (workspace_id, media_item_id, discovered_at DESC);

CREATE INDEX idx_discoveries_source
    ON discoveries (workspace_id, source_id);

CREATE INDEX idx_activities_workspace_date
    ON activities (workspace_id, created_at DESC);

CREATE INDEX idx_list_items_media
    ON list_items (media_item_id);

CREATE INDEX idx_media_statuses_workspace_user
    ON media_statuses (workspace_id, user_id);

CREATE INDEX idx_status_history_media_user_date
    ON status_history (workspace_id, media_item_id, user_id, changed_at DESC);

CREATE INDEX idx_notes_workspace_media_created
    ON notes (workspace_id, media_item_id, created_at DESC);

CREATE INDEX idx_lists_workspace_type
    ON lists (workspace_id, media_type);

CREATE INDEX idx_artists_workspace_name
    ON artists (workspace_id, name);

CREATE INDEX idx_sources_workspace_name
    ON sources (workspace_id, name);

-- +goose Down

DROP INDEX IF EXISTS idx_sources_workspace_name;
DROP INDEX IF EXISTS idx_artists_workspace_name;
DROP INDEX IF EXISTS idx_lists_workspace_type;
DROP INDEX IF EXISTS idx_notes_workspace_media_created;
DROP INDEX IF EXISTS idx_status_history_media_user_date;
DROP INDEX IF EXISTS idx_media_statuses_workspace_user;
DROP INDEX IF EXISTS idx_list_items_media;
DROP INDEX IF EXISTS idx_activities_workspace_date;
DROP INDEX IF EXISTS idx_discoveries_source;
DROP INDEX IF EXISTS idx_discoveries_media_date;
DROP INDEX IF EXISTS idx_media_workspace_title;
DROP INDEX IF EXISTS idx_media_workspace_type;
