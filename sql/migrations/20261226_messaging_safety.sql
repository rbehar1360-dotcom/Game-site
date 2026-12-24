BEGIN;

CREATE TABLE IF NOT EXISTS public.user_blocks (
    blocker_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    blocked_user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (blocker_id, blocked_user_id),
    CHECK (blocker_id <> blocked_user_id)
);

ALTER TABLE public.user_blocks ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS user_blocks_read_own ON public.user_blocks;
CREATE POLICY user_blocks_read_own
    ON public.user_blocks FOR SELECT TO authenticated
    USING (blocker_id = auth.uid());
DROP POLICY IF EXISTS user_blocks_insert_own ON public.user_blocks;
CREATE POLICY user_blocks_insert_own
    ON public.user_blocks FOR INSERT TO authenticated
    WITH CHECK (blocker_id = auth.uid() AND blocker_id <> blocked_user_id);
DROP POLICY IF EXISTS user_blocks_delete_own ON public.user_blocks;
CREATE POLICY user_blocks_delete_own
    ON public.user_blocks FOR DELETE TO authenticated
    USING (blocker_id = auth.uid());
REVOKE ALL ON TABLE public.user_blocks FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, DELETE ON TABLE public.user_blocks TO authenticated;

CREATE TABLE IF NOT EXISTS public.user_mutes (
    user_id uuid PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
    muted_by uuid NOT NULL REFERENCES auth.users (id),
    created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.user_mutes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.user_mutes FROM PUBLIC, anon, authenticated;

CREATE TABLE IF NOT EXISTS public.private_message_reports (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    reporter_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    reported_user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    message_id bigint REFERENCES public.private_messages (id) ON DELETE SET NULL,
    message_text text,
    reason text NOT NULL CHECK (char_length(btrim(reason)) BETWEEN 5 AND 1000),
    status text NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'resolved')),
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (reporter_id <> reported_user_id),
    UNIQUE (reporter_id, message_id)
);

CREATE INDEX IF NOT EXISTS private_message_reports_status_created_at_idx
    ON public.private_message_reports (status, created_at DESC);

ALTER TABLE public.private_message_reports ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.private_message_reports FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.enforce_private_message_safety()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
BEGIN
    IF auth.uid() IS NULL OR NEW.sender_id IS DISTINCT FROM auth.uid() THEN
        RAISE EXCEPTION 'Messages must be sent by the signed-in user'
            USING ERRCODE = '42501';
    END IF;

    IF EXISTS (
        SELECT 1 FROM public.user_mutes AS muted
        WHERE muted.user_id = NEW.sender_id
    ) THEN
        RAISE EXCEPTION 'Messaging is disabled for this account'
            USING ERRCODE = '42501';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.user_blocks AS blocked
        WHERE (blocked.blocker_id = NEW.sender_id
               AND blocked.blocked_user_id = NEW.recipient_id)
           OR (blocked.blocker_id = NEW.recipient_id
               AND blocked.blocked_user_id = NEW.sender_id)
    ) THEN
        RAISE EXCEPTION 'This conversation is unavailable'
            USING ERRCODE = '42501';
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS enforce_private_message_safety
    ON public.private_messages;
CREATE TRIGGER enforce_private_message_safety
    BEFORE INSERT ON public.private_messages
    FOR EACH ROW EXECUTE FUNCTION public.enforce_private_message_safety();

CREATE OR REPLACE FUNCTION public.enforce_chat_message_safety()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
BEGIN
    IF auth.uid() IS NULL OR NEW.user_id IS DISTINCT FROM auth.uid() THEN
        RAISE EXCEPTION 'Chat messages must be sent by the signed-in user'
            USING ERRCODE = '42501';
    END IF;

    IF EXISTS (
        SELECT 1 FROM public.user_mutes AS muted
        WHERE muted.user_id = NEW.user_id
    ) THEN
        RAISE EXCEPTION 'Chat is disabled for this account'
            USING ERRCODE = '42501';
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS enforce_chat_message_safety
    ON public.chat_messages;
CREATE TRIGGER enforce_chat_message_safety
    BEFORE INSERT ON public.chat_messages
    FOR EACH ROW EXECUTE FUNCTION public.enforce_chat_message_safety();

CREATE OR REPLACE FUNCTION public.block_user(target_user_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    current_user_id uuid := auth.uid();
BEGIN
    IF current_user_id IS NULL THEN
        RAISE EXCEPTION 'Sign-in required' USING ERRCODE = '42501';
    END IF;
    IF target_user_id IS NULL OR target_user_id = current_user_id THEN
        RAISE EXCEPTION 'Choose another user to block' USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.user_blocks (blocker_id, blocked_user_id)
    VALUES (current_user_id, target_user_id)
    ON CONFLICT (blocker_id, blocked_user_id) DO NOTHING;
    RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.unblock_user(target_user_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
BEGIN
    IF auth.uid() IS NULL THEN
        RAISE EXCEPTION 'Sign-in required' USING ERRCODE = '42501';
    END IF;

    DELETE FROM public.user_blocks
    WHERE blocker_id = auth.uid()
      AND blocked_user_id = target_user_id;
    RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_my_blocked_users()
RETURNS TABLE (blocked_user_id uuid, username text, blocked_at timestamptz)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
    SELECT
        blocked.blocked_user_id,
        COALESCE(
            NULLIF(btrim(account.raw_user_meta_data ->> 'username'), ''),
            NULLIF(btrim(account.raw_user_meta_data ->> 'display_name'), ''),
            'Player'
        )::text,
        blocked.created_at
    FROM public.user_blocks AS blocked
    JOIN auth.users AS account ON account.id = blocked.blocked_user_id
    WHERE blocked.blocker_id = auth.uid()
    ORDER BY blocked.created_at DESC;
$$;

CREATE OR REPLACE FUNCTION public.submit_private_message_report(
    target_user_id uuid,
    target_message_id bigint,
    report_reason text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    reporter uuid := auth.uid();
    captured_message text;
    report_id uuid;
    normalized_reason text := btrim(COALESCE(report_reason, ''));
BEGIN
    IF reporter IS NULL THEN
        RAISE EXCEPTION 'Sign-in required' USING ERRCODE = '42501';
    END IF;
    IF target_user_id IS NULL OR target_user_id = reporter THEN
        RAISE EXCEPTION 'Choose another user to report' USING ERRCODE = '22023';
    END IF;
    IF char_length(normalized_reason) < 5 OR char_length(normalized_reason) > 1000 THEN
        RAISE EXCEPTION 'The report reason must be between 5 and 1000 characters'
            USING ERRCODE = '22023';
    END IF;

    IF target_message_id IS NOT NULL THEN
        SELECT message.message
        INTO captured_message
        FROM public.private_messages AS message
        WHERE message.id = target_message_id
          AND message.sender_id = target_user_id
          AND message.recipient_id = reporter;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'The reported message could not be verified'
                USING ERRCODE = '22023';
        END IF;
    END IF;

    INSERT INTO public.private_message_reports (
        reporter_id, reported_user_id, message_id, message_text, reason
    )
    VALUES (reporter, target_user_id, target_message_id, captured_message, normalized_reason)
    RETURNING id INTO report_id;

    RETURN report_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_list_private_message_reports()
RETURNS SETOF jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;

    RETURN QUERY
    SELECT to_jsonb(report) || jsonb_build_object(
        'reporter_username', COALESCE(
            NULLIF(btrim(reporter.raw_user_meta_data ->> 'username'), ''),
            NULLIF(btrim(reporter.raw_user_meta_data ->> 'display_name'), ''),
            'Player'
        ),
        'reported_username', COALESCE(
            NULLIF(btrim(reported.raw_user_meta_data ->> 'username'), ''),
            NULLIF(btrim(reported.raw_user_meta_data ->> 'display_name'), ''),
            'Player'
        ),
        'is_muted', EXISTS (
            SELECT 1 FROM public.user_mutes AS muted
            WHERE muted.user_id = report.reported_user_id
        )
    )
    FROM public.private_message_reports AS report
    JOIN auth.users AS reporter ON reporter.id = report.reporter_id
    JOIN auth.users AS reported ON reported.id = report.reported_user_id
    WHERE report.status = 'pending'
       OR EXISTS (
            SELECT 1 FROM public.user_mutes AS muted
            WHERE muted.user_id = report.reported_user_id
       )
    ORDER BY
        CASE WHEN report.status = 'pending' THEN 0 ELSE 1 END,
        report.created_at DESC
    LIMIT 200;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_set_user_mute(
    target_user_id uuid,
    should_mute boolean
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    IF target_user_id IS NULL OR should_mute IS NULL THEN
        RAISE EXCEPTION 'A user and mute action are required' USING ERRCODE = '22023';
    END IF;
    IF EXISTS (
        SELECT 1 FROM public.user_ranks
        WHERE user_id = target_user_id AND rank = 'OWNER'
    ) THEN
        RAISE EXCEPTION 'Owner accounts cannot be muted' USING ERRCODE = '42501';
    END IF;

    IF should_mute THEN
        INSERT INTO public.user_mutes (user_id, muted_by)
        VALUES (target_user_id, auth.uid())
        ON CONFLICT (user_id)
        DO UPDATE SET muted_by = EXCLUDED.muted_by, created_at = now();
    ELSE
        DELETE FROM public.user_mutes WHERE user_id = target_user_id;
    END IF;
    RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_resolve_private_message_report(
    target_report_id uuid
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    affected_rows integer;
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;

    UPDATE public.private_message_reports
    SET status = 'resolved'
    WHERE id = target_report_id AND status = 'pending';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows = 0 THEN
        RAISE EXCEPTION 'Pending report not found' USING ERRCODE = '22023';
    END IF;
    RETURN true;
END;
$$;

REVOKE ALL ON FUNCTION public.enforce_private_message_safety() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.enforce_chat_message_safety() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.block_user(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.unblock_user(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_my_blocked_users() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.submit_private_message_report(uuid, bigint, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_list_private_message_reports() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_set_user_mute(uuid, boolean) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_resolve_private_message_report(uuid) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.block_user(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.unblock_user(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_my_blocked_users() TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_private_message_report(uuid, bigint, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_private_message_reports() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_user_mute(uuid, boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_resolve_private_message_report(uuid) TO authenticated;

COMMIT;
