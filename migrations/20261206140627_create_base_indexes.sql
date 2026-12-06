-- +goose Up
CREATE INDEX idx_media_workspace_type
    ON media_items (workspace_id, media_type);

CREATE INDEX idx_media_title
    ON media_items (workspace_id, title);

CREATE INDEX idx_discoveries_media
    ON discoveries (workspace_id, media_item_id, discovered_at DESC);

CREATE INDEX idx_discoveries_source
    ON discoveries (workspace_id, source_id);

CREATE INDEX idx_activities_workspace_date
    ON activities (workspace_id, created_at DESC);

CREATE INDEX idx_list_items_media
    ON list_items (media_item_id);

CREATE INDEX idx_media_status_user
    ON media_statuses (user_id, status_id);

-- +goose Down
DROP INDEX IF EXISTS idx_media_workspace_type;

DROP INDEX IF EXISTS idx_media_title;

DROP INDEX IF EXISTS idx_discoveries_media;

DROP INDEX IF EXISTS idx_discoveries_source;

DROP INDEX IF EXISTS idx_activities_workspace_date;

DROP INDEX IF EXISTS idx_list_items_media;

DROP INDEX IF EXISTS idx_media_status_user;
