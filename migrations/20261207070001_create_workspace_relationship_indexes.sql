-- +goose Up

-- These indexes must be created after the workspace_id columns are added to
-- list_items and media_tags by the workspace-scoped FK migration.
CREATE INDEX idx_list_items_workspace_list_position
    ON list_items (workspace_id, list_id, position);

CREATE INDEX idx_media_tags_workspace_tag
    ON media_tags (workspace_id, tag_id);

-- +goose Down

DROP INDEX IF EXISTS idx_media_tags_workspace_tag;
DROP INDEX IF EXISTS idx_list_items_workspace_list_position;
