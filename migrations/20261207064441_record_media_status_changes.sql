-- +goose Up

-- +goose StatementBegin
CREATE OR REPLACE FUNCTION record_media_status_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO status_history (
            id,
            workspace_id,
            media_item_id,
            user_id,
            old_status_id,
            new_status_id,
            changed_at
        )
        VALUES (
            gen_random_uuid(),
            NEW.workspace_id,
            NEW.media_item_id,
            NEW.user_id,
            NULL,
            NEW.status_id,
            NEW.updated_at
        );

        RETURN NEW;
    END IF;

    IF OLD.status_id IS DISTINCT FROM NEW.status_id THEN
        INSERT INTO status_history (
            id,
            workspace_id,
            media_item_id,
            user_id,
            old_status_id,
            new_status_id,
            changed_at
        )
        VALUES (
            gen_random_uuid(),
            NEW.workspace_id,
            NEW.media_item_id,
            NEW.user_id,
            OLD.status_id,
            NEW.status_id,
            NEW.updated_at
        );
    END IF;

    RETURN NEW;
END;
$$;
-- +goose StatementEnd

CREATE TRIGGER trg_record_media_status_change
AFTER INSERT OR UPDATE OF status_id
ON media_statuses
FOR EACH ROW
EXECUTE FUNCTION record_media_status_change();

-- +goose Down

DROP TRIGGER IF EXISTS trg_record_media_status_change ON media_statuses;
DROP FUNCTION IF EXISTS record_media_status_change();
