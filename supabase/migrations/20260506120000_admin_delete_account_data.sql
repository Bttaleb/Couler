-- Cleans all app data tied to auth user `p_user_id`. Called only from Edge Function using service_role.
--
-- Some databases use non-standard PK / auth-link column names (e.g. collections.collection_id,
-- profiles.user_id). This version resolves common variants via information_schema instead of assuming `id`.

CREATE OR REPLACE FUNCTION public.admin_delete_account_data(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $body$
DECLARE
    collections_pk text;
    looks_pk text;
    profiles_uid text;
BEGIN
    SELECT
        CASE
            WHEN EXISTS (
                SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'public' AND table_name = 'collections' AND column_name = 'id'
            ) THEN 'id'
            WHEN EXISTS (
                SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'public' AND table_name = 'collections' AND column_name = 'collection_id'
            ) THEN 'collection_id'
            ELSE NULL
        END
    INTO collections_pk;

    SELECT
        CASE
            WHEN EXISTS (
                SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'public' AND table_name = 'looks' AND column_name = 'id'
            ) THEN 'id'
            WHEN EXISTS (
                SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'public' AND table_name = 'looks' AND column_name = 'look_id'
            ) THEN 'look_id'
            ELSE NULL
        END
    INTO looks_pk;

    SELECT
        CASE
            WHEN EXISTS (
                SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'public' AND table_name = 'profiles' AND column_name = 'id'
            ) THEN 'id'
            WHEN EXISTS (
                SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'public' AND table_name = 'profiles' AND column_name = 'user_id'
            ) THEN 'user_id'
            ELSE NULL
        END
    INTO profiles_uid;

    IF collections_pk IS NULL THEN
        RAISE EXCEPTION 'admin_delete_account_data: collections PK column not found (expected id or collection_id)';
    END IF;
    IF looks_pk IS NULL THEN
        RAISE EXCEPTION 'admin_delete_account_data: looks PK column not found (expected id or look_id)';
    END IF;
    IF profiles_uid IS NULL THEN
        RAISE EXCEPTION 'admin_delete_account_data: profiles auth column not found (expected id or user_id)';
    END IF;

    EXECUTE format($dyn$
        DELETE FROM fabric_links fl
        WHERE EXISTS (
            SELECT 1
            FROM garments g
            JOIN looks l ON l.%I = g.look_id
            JOIN collections c ON c.%I = l.collection_id
            WHERE fl.garment_id = g.id AND c.user_id = $1
        )
    $dyn$, looks_pk, collections_pk)
    USING p_user_id;

    DELETE FROM fabric_links fl
    WHERE EXISTS (
        SELECT 1 FROM fabrics f
        WHERE fl.fabric_id = f.id AND f.user_id = p_user_id
    );

    EXECUTE format($dyn$
        DELETE FROM fit_notes fn
        WHERE EXISTS (
            SELECT 1
            FROM looks l
            JOIN collections c ON c.%I = l.collection_id
            WHERE fn.look_id = l.%I AND c.user_id = $1
        )
    $dyn$, collections_pk, looks_pk)
    USING p_user_id;

    EXECUTE format($dyn$
        DELETE FROM approvals a
        WHERE EXISTS (
            SELECT 1
            FROM looks l
            JOIN collections c ON c.%I = l.collection_id
            WHERE a.look_id = l.%I AND c.user_id = $1
        )
    $dyn$, collections_pk, looks_pk)
    USING p_user_id;

    EXECUTE format($dyn$
        DELETE FROM media m
        WHERE m.collection_id IN (SELECT %I FROM collections WHERE user_id = $1)
           OR EXISTS (
                SELECT 1
                FROM looks l
                JOIN collections c ON c.%I = l.collection_id
                WHERE m.look_id = l.%I AND c.user_id = $1
            )
    $dyn$, collections_pk, collections_pk, looks_pk)
    USING p_user_id;

    EXECUTE format($dyn$
        DELETE FROM garments g
        WHERE EXISTS (
            SELECT 1
            FROM looks l
            JOIN collections c ON c.%I = l.collection_id
            WHERE g.look_id = l.%I AND c.user_id = $1
        )
    $dyn$, collections_pk, looks_pk)
    USING p_user_id;

    EXECUTE format($dyn$
        DELETE FROM looks WHERE collection_id IN (
            SELECT %I FROM collections WHERE user_id = $1
        )
    $dyn$, collections_pk)
    USING p_user_id;

    EXECUTE format($dyn$
        DELETE FROM sign_offs WHERE collection_id IN (
            SELECT %I FROM collections WHERE user_id = $1
        )
    $dyn$, collections_pk)
    USING p_user_id;

    DELETE FROM fabrics WHERE user_id = p_user_id;

    DELETE FROM collections WHERE user_id = p_user_id;

    EXECUTE format($dyn$
        DELETE FROM profiles WHERE %I = $1
    $dyn$, profiles_uid)
    USING p_user_id;
END;
$body$;

REVOKE ALL ON FUNCTION public.admin_delete_account_data(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.admin_delete_account_data(uuid) TO service_role;
