-- +goose Up

-- Composite unique keys needed as targets for workspace-scoped foreign keys.
ALTER TABLE lists
    ADD CONSTRAINT uq_lists_workspace_id_id UNIQUE (workspace_id, id);

ALTER TABLE tags
    ADD CONSTRAINT uq_tags_workspace_id_id UNIQUE (workspace_id, id);


-- list_items: derive workspace ownership from its list before adding constraints.
ALTER TABLE list_items
    ADD COLUMN workspace_id UUID;

UPDATE list_items li
SET workspace_id = l.workspace_id
FROM lists l
WHERE l.id = li.list_id;

ALTER TABLE list_items
    ALTER COLUMN workspace_id SET NOT NULL;

ALTER TABLE list_items
    DROP CONSTRAINT list_items_list_id_fkey,
    DROP CONSTRAINT list_items_media_item_id_fkey,
    DROP CONSTRAINT list_items_added_by_fkey;

ALTER TABLE list_items
    ADD CONSTRAINT fk_list_items_list_workspace
        FOREIGN KEY (workspace_id, list_id)
        REFERENCES lists (workspace_id, id)
        ON DELETE CASCADE,
    ADD CONSTRAINT fk_list_items_media_workspace
        FOREIGN KEY (workspace_id, media_item_id)
        REFERENCES media_items (workspace_id, id)
        ON DELETE CASCADE,
    ADD CONSTRAINT fk_list_items_added_by_member
        FOREIGN KEY (workspace_id, added_by)
        REFERENCES workspace_members (workspace_id, user_id);


-- media_tags: derive workspace ownership from the media item.
ALTER TABLE media_tags
    ADD COLUMN workspace_id UUID;

UPDATE media_tags mt
SET workspace_id = mi.workspace_id
FROM media_items mi
WHERE mi.id = mt.media_item_id;

ALTER TABLE media_tags
    ALTER COLUMN workspace_id SET NOT NULL;

ALTER TABLE media_tags
    DROP CONSTRAINT media_tags_media_item_id_fkey,
    DROP CONSTRAINT media_tags_tag_id_fkey;

ALTER TABLE media_tags
    ADD CONSTRAINT fk_media_tags_media_workspace
        FOREIGN KEY (workspace_id, media_item_id)
        REFERENCES media_items (workspace_id, id)
        ON DELETE CASCADE,
    ADD CONSTRAINT fk_media_tags_tag_workspace
        FOREIGN KEY (workspace_id, tag_id)
        REFERENCES tags (workspace_id, id)
        ON DELETE CASCADE;


-- media_statuses
ALTER TABLE media_statuses
    DROP CONSTRAINT media_statuses_media_item_id_fkey,
    DROP CONSTRAINT media_statuses_status_id_fkey,
    DROP CONSTRAINT media_statuses_user_id_fkey;

ALTER TABLE media_statuses
    ADD CONSTRAINT fk_media_statuses_media_workspace
        FOREIGN KEY (workspace_id, media_item_id)
        REFERENCES media_items (workspace_id, id)
        ON DELETE CASCADE,
    ADD CONSTRAINT fk_media_statuses_status_workspace
        FOREIGN KEY (workspace_id, status_id)
        REFERENCES statuses (workspace_id, id),
    ADD CONSTRAINT fk_media_statuses_member
        FOREIGN KEY (workspace_id, user_id)
        REFERENCES workspace_members (workspace_id, user_id);


-- discoveries
ALTER TABLE discoveries
    DROP CONSTRAINT discoveries_media_item_id_fkey,
    DROP CONSTRAINT discoveries_source_id_fkey,
    DROP CONSTRAINT discoveries_discovered_by_fkey;

ALTER TABLE discoveries
    ADD CONSTRAINT fk_discoveries_media_workspace
        FOREIGN KEY (workspace_id, media_item_id)
        REFERENCES media_items (workspace_id, id),
    ADD CONSTRAINT fk_discoveries_source_workspace
        FOREIGN KEY (workspace_id, source_id)
        REFERENCES sources (workspace_id, id),
    ADD CONSTRAINT fk_discoveries_member
        FOREIGN KEY (workspace_id, discovered_by)
        REFERENCES workspace_members (workspace_id, user_id);


-- status_history
ALTER TABLE status_history
    DROP CONSTRAINT status_history_media_item_id_fkey,
    DROP CONSTRAINT status_history_user_id_fkey,
    DROP CONSTRAINT status_history_old_status_id_fkey,
    DROP CONSTRAINT status_history_new_status_id_fkey;

ALTER TABLE status_history
    ADD CONSTRAINT fk_status_history_media_workspace
        FOREIGN KEY (workspace_id, media_item_id)
        REFERENCES media_items (workspace_id, id),
    ADD CONSTRAINT fk_status_history_old_status_workspace
        FOREIGN KEY (workspace_id, old_status_id)
        REFERENCES statuses (workspace_id, id),
    ADD CONSTRAINT fk_status_history_new_status_workspace
        FOREIGN KEY (workspace_id, new_status_id)
        REFERENCES statuses (workspace_id, id),
    ADD CONSTRAINT fk_status_history_member
        FOREIGN KEY (workspace_id, user_id)
        REFERENCES workspace_members (workspace_id, user_id);


-- notes
ALTER TABLE notes
    DROP CONSTRAINT notes_media_item_id_fkey,
    DROP CONSTRAINT notes_author_id_fkey;

ALTER TABLE notes
    ADD CONSTRAINT fk_notes_media_workspace
        FOREIGN KEY (workspace_id, media_item_id)
        REFERENCES media_items (workspace_id, id)
        ON DELETE CASCADE,
    ADD CONSTRAINT fk_notes_author_member
        FOREIGN KEY (workspace_id, author_id)
        REFERENCES workspace_members (workspace_id, user_id);


-- activities
ALTER TABLE activities
    DROP CONSTRAINT activities_actor_id_fkey,
    DROP CONSTRAINT activities_media_item_id_fkey;

ALTER TABLE activities
    ADD CONSTRAINT fk_activities_media_workspace
        FOREIGN KEY (workspace_id, media_item_id)
        REFERENCES media_items (workspace_id, id),
    ADD CONSTRAINT fk_activities_member
        FOREIGN KEY (workspace_id, actor_id)
        REFERENCES workspace_members (workspace_id, user_id);


-- Workspace-owned records: creator must be a workspace member.
ALTER TABLE lists
    DROP CONSTRAINT lists_created_by_fkey;

ALTER TABLE lists
    ADD CONSTRAINT fk_lists_created_by_member
        FOREIGN KEY (workspace_id, created_by)
        REFERENCES workspace_members (workspace_id, user_id);

ALTER TABLE media_items
    DROP CONSTRAINT media_items_created_by_fkey;

ALTER TABLE media_items
    ADD CONSTRAINT fk_media_items_created_by_member
        FOREIGN KEY (workspace_id, created_by)
        REFERENCES workspace_members (workspace_id, user_id);

ALTER TABLE artists
    DROP CONSTRAINT artists_created_by_fkey;

ALTER TABLE artists
    ADD CONSTRAINT fk_artists_created_by_member
        FOREIGN KEY (workspace_id, created_by)
        REFERENCES workspace_members (workspace_id, user_id);

ALTER TABLE sources
    DROP CONSTRAINT sources_created_by_fkey;

ALTER TABLE sources
    ADD CONSTRAINT fk_sources_created_by_member
        FOREIGN KEY (workspace_id, created_by)
        REFERENCES workspace_members (workspace_id, user_id);

ALTER TABLE tags
    DROP CONSTRAINT tags_created_by_fkey;

ALTER TABLE tags
    ADD CONSTRAINT fk_tags_created_by_member
        FOREIGN KEY (workspace_id, created_by)
        REFERENCES workspace_members (workspace_id, user_id);


-- +goose Down

ALTER TABLE tags
    DROP CONSTRAINT fk_tags_created_by_member;

ALTER TABLE tags
    ADD CONSTRAINT tags_created_by_fkey
        FOREIGN KEY (created_by) REFERENCES users (id);

ALTER TABLE sources
    DROP CONSTRAINT fk_sources_created_by_member;

ALTER TABLE sources
    ADD CONSTRAINT sources_created_by_fkey
        FOREIGN KEY (created_by) REFERENCES users (id);

ALTER TABLE artists
    DROP CONSTRAINT fk_artists_created_by_member;

ALTER TABLE artists
    ADD CONSTRAINT artists_created_by_fkey
        FOREIGN KEY (created_by) REFERENCES users (id);

ALTER TABLE media_items
    DROP CONSTRAINT fk_media_items_created_by_member;

ALTER TABLE media_items
    ADD CONSTRAINT media_items_created_by_fkey
        FOREIGN KEY (created_by) REFERENCES users (id);

ALTER TABLE lists
    DROP CONSTRAINT fk_lists_created_by_member;

ALTER TABLE lists
    ADD CONSTRAINT lists_created_by_fkey
        FOREIGN KEY (created_by) REFERENCES users (id);

ALTER TABLE activities
    DROP CONSTRAINT fk_activities_media_workspace,
    DROP CONSTRAINT fk_activities_member;

ALTER TABLE activities
    ADD CONSTRAINT activities_media_item_id_fkey
        FOREIGN KEY (media_item_id) REFERENCES media_items (id),
    ADD CONSTRAINT activities_actor_id_fkey
        FOREIGN KEY (actor_id) REFERENCES users (id);

ALTER TABLE notes
    DROP CONSTRAINT fk_notes_media_workspace,
    DROP CONSTRAINT fk_notes_author_member;

ALTER TABLE notes
    ADD CONSTRAINT notes_media_item_id_fkey
        FOREIGN KEY (media_item_id) REFERENCES media_items (id) ON DELETE CASCADE,
    ADD CONSTRAINT notes_author_id_fkey
        FOREIGN KEY (author_id) REFERENCES users (id);

ALTER TABLE status_history
    DROP CONSTRAINT fk_status_history_media_workspace,
    DROP CONSTRAINT fk_status_history_old_status_workspace,
    DROP CONSTRAINT fk_status_history_new_status_workspace,
    DROP CONSTRAINT fk_status_history_member;

ALTER TABLE status_history
    ADD CONSTRAINT status_history_media_item_id_fkey
        FOREIGN KEY (media_item_id) REFERENCES media_items (id),
    ADD CONSTRAINT status_history_user_id_fkey
        FOREIGN KEY (user_id) REFERENCES users (id),
    ADD CONSTRAINT status_history_old_status_id_fkey
        FOREIGN KEY (old_status_id) REFERENCES statuses (id),
    ADD CONSTRAINT status_history_new_status_id_fkey
        FOREIGN KEY (new_status_id) REFERENCES statuses (id);

ALTER TABLE discoveries
    DROP CONSTRAINT fk_discoveries_media_workspace,
    DROP CONSTRAINT fk_discoveries_source_workspace,
    DROP CONSTRAINT fk_discoveries_member;

ALTER TABLE discoveries
    ADD CONSTRAINT discoveries_media_item_id_fkey
        FOREIGN KEY (media_item_id) REFERENCES media_items (id),
    ADD CONSTRAINT discoveries_source_id_fkey
        FOREIGN KEY (source_id) REFERENCES sources (id),
    ADD CONSTRAINT discoveries_discovered_by_fkey
        FOREIGN KEY (discovered_by) REFERENCES users (id);

ALTER TABLE media_statuses
    DROP CONSTRAINT fk_media_statuses_media_workspace,
    DROP CONSTRAINT fk_media_statuses_status_workspace,
    DROP CONSTRAINT fk_media_statuses_member;

ALTER TABLE media_statuses
    ADD CONSTRAINT media_statuses_media_item_id_fkey
        FOREIGN KEY (media_item_id) REFERENCES media_items (id) ON DELETE CASCADE,
    ADD CONSTRAINT media_statuses_status_id_fkey
        FOREIGN KEY (status_id) REFERENCES statuses (id),
    ADD CONSTRAINT media_statuses_user_id_fkey
        FOREIGN KEY (user_id) REFERENCES users (id);

ALTER TABLE media_tags
    DROP CONSTRAINT fk_media_tags_media_workspace,
    DROP CONSTRAINT fk_media_tags_tag_workspace;

ALTER TABLE media_tags
    ADD CONSTRAINT media_tags_media_item_id_fkey
        FOREIGN KEY (media_item_id) REFERENCES media_items (id) ON DELETE CASCADE,
    ADD CONSTRAINT media_tags_tag_id_fkey
        FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE;

ALTER TABLE media_tags
    DROP COLUMN workspace_id;

ALTER TABLE list_items
    DROP CONSTRAINT fk_list_items_list_workspace,
    DROP CONSTRAINT fk_list_items_media_workspace,
    DROP CONSTRAINT fk_list_items_added_by_member;

ALTER TABLE list_items
    ADD CONSTRAINT list_items_list_id_fkey
        FOREIGN KEY (list_id) REFERENCES lists (id) ON DELETE CASCADE,
    ADD CONSTRAINT list_items_media_item_id_fkey
        FOREIGN KEY (media_item_id) REFERENCES media_items (id) ON DELETE CASCADE,
    ADD CONSTRAINT list_items_added_by_fkey
        FOREIGN KEY (added_by) REFERENCES users (id);

ALTER TABLE list_items
    DROP COLUMN workspace_id;

ALTER TABLE tags
    DROP CONSTRAINT uq_tags_workspace_id_id;

ALTER TABLE lists
    DROP CONSTRAINT uq_lists_workspace_id_id;
