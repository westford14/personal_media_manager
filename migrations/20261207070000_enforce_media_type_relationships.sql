-- +goose Up

-- A track's album must actually be an album subtype, not merely any media item.
ALTER TABLE tracks
    DROP CONSTRAINT tracks_album_id_fkey;

ALTER TABLE tracks
    ADD CONSTRAINT fk_tracks_album
        FOREIGN KEY (album_id)
        REFERENCES albums (media_item_id);

ALTER TABLE tracks
    ADD CONSTRAINT chk_tracks_album_not_self
        CHECK (album_id IS NULL OR album_id <> media_item_id);


-- Validate that each subtype row matches media_items.media_type.
CREATE OR REPLACE FUNCTION validate_media_subtype()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    actual_type media_item_enum;
    expected_type media_item_enum;
BEGIN
    expected_type := TG_ARGV[0]::media_item_enum;

    SELECT media_type
      INTO actual_type
      FROM media_items
     WHERE id = NEW.media_item_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Media item % does not exist', NEW.media_item_id;
    END IF;

    IF actual_type IS DISTINCT FROM expected_type THEN
        RAISE EXCEPTION
            'Media item % has type %, expected %',
            NEW.media_item_id, actual_type, expected_type;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_movie_type
BEFORE INSERT OR UPDATE OF media_item_id ON movies
FOR EACH ROW EXECUTE FUNCTION validate_media_subtype('movie');

CREATE TRIGGER trg_validate_book_type
BEFORE INSERT OR UPDATE OF media_item_id ON books
FOR EACH ROW EXECUTE FUNCTION validate_media_subtype('book');

CREATE TRIGGER trg_validate_album_type
BEFORE INSERT OR UPDATE OF media_item_id ON albums
FOR EACH ROW EXECUTE FUNCTION validate_media_subtype('album');

CREATE TRIGGER trg_validate_track_type
BEFORE INSERT OR UPDATE OF media_item_id ON tracks
FOR EACH ROW EXECUTE FUNCTION validate_media_subtype('track');


-- Prevent changing a media item's type after its subtype row has been created.
CREATE OR REPLACE FUNCTION prevent_media_type_change_with_subtype()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.media_type IS DISTINCT FROM OLD.media_type
       AND (
           EXISTS (SELECT 1 FROM movies WHERE media_item_id = OLD.id)
        OR EXISTS (SELECT 1 FROM books WHERE media_item_id = OLD.id)
        OR EXISTS (SELECT 1 FROM albums WHERE media_item_id = OLD.id)
        OR EXISTS (SELECT 1 FROM tracks WHERE media_item_id = OLD.id)
       )
    THEN
        RAISE EXCEPTION
            'Cannot change media_type while a subtype row exists for media item %',
            OLD.id;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_prevent_media_type_change
BEFORE UPDATE OF media_type ON media_items
FOR EACH ROW EXECUTE FUNCTION prevent_media_type_change_with_subtype();


-- Lists may only contain items of their declared media type.
CREATE OR REPLACE FUNCTION validate_list_item_media_type()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    expected_type media_item_enum;
    actual_type media_item_enum;
BEGIN
    SELECT media_type INTO expected_type
      FROM lists
     WHERE id = NEW.list_id AND workspace_id = NEW.workspace_id;

    SELECT media_type INTO actual_type
      FROM media_items
     WHERE id = NEW.media_item_id AND workspace_id = NEW.workspace_id;

    IF expected_type IS NULL OR actual_type IS NULL THEN
        RAISE EXCEPTION 'List or media item was not found in workspace %',
            NEW.workspace_id;
    END IF;

    IF expected_type IS DISTINCT FROM actual_type THEN
        RAISE EXCEPTION 'List media type % does not match media item type %',
            expected_type, actual_type;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_list_item_media_type
BEFORE INSERT OR UPDATE OF workspace_id, list_id, media_item_id ON list_items
FOR EACH ROW EXECUTE FUNCTION validate_list_item_media_type();


-- A user's status must be for the same media type as the item.
CREATE OR REPLACE FUNCTION validate_media_status_type()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    item_type media_item_enum;
    status_type media_item_enum;
BEGIN
    SELECT media_type INTO item_type
      FROM media_items
     WHERE id = NEW.media_item_id AND workspace_id = NEW.workspace_id;

    SELECT media_type INTO status_type
      FROM statuses
     WHERE id = NEW.status_id AND workspace_id = NEW.workspace_id;

    IF item_type IS NULL OR status_type IS NULL THEN
        RAISE EXCEPTION 'Media item or status was not found in workspace %',
            NEW.workspace_id;
    END IF;

    IF item_type IS DISTINCT FROM status_type THEN
        RAISE EXCEPTION 'Status media type % does not match media item type %',
            status_type, item_type;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_media_status_type
BEFORE INSERT OR UPDATE OF workspace_id, media_item_id, status_id ON media_statuses
FOR EACH ROW EXECUTE FUNCTION validate_media_status_type();


-- Keep per-user status timestamps current. The history trigger reads NEW.updated_at.
CREATE TRIGGER trg_media_statuses_updated_at
BEFORE UPDATE ON media_statuses
FOR EACH ROW EXECUTE FUNCTION set_updated_at();


-- +goose Down

DROP TRIGGER IF EXISTS trg_media_statuses_updated_at ON media_statuses;
DROP TRIGGER IF EXISTS trg_validate_media_status_type ON media_statuses;
DROP FUNCTION IF EXISTS validate_media_status_type();

DROP TRIGGER IF EXISTS trg_validate_list_item_media_type ON list_items;
DROP FUNCTION IF EXISTS validate_list_item_media_type();

DROP TRIGGER IF EXISTS trg_prevent_media_type_change ON media_items;
DROP FUNCTION IF EXISTS prevent_media_type_change_with_subtype();

DROP TRIGGER IF EXISTS trg_validate_track_type ON tracks;
DROP TRIGGER IF EXISTS trg_validate_album_type ON albums;
DROP TRIGGER IF EXISTS trg_validate_book_type ON books;
DROP TRIGGER IF EXISTS trg_validate_movie_type ON movies;
DROP FUNCTION IF EXISTS validate_media_subtype();

ALTER TABLE tracks
    DROP CONSTRAINT chk_tracks_album_not_self,
    DROP CONSTRAINT fk_tracks_album;

ALTER TABLE tracks
    ADD CONSTRAINT tracks_album_id_fkey
        FOREIGN KEY (album_id) REFERENCES media_items (id);
