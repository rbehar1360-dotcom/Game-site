BEGIN;

DO $$
DECLARE
    available_signatures text;
BEGIN
    SELECT string_agg(
        proc.oid::regprocedure::text,
        ', ' ORDER BY proc.oid::regprocedure::text
    )
    INTO available_signatures
    FROM pg_catalog.pg_proc AS proc
    JOIN pg_catalog.pg_namespace AS ns
        ON ns.oid = proc.pronamespace
    WHERE ns.nspname = 'public'
      AND proc.proname = 'add_game_playtime'
      AND proc.pronargs >= 2
      AND proc.pronargs - proc.pronargdefaults <= 2
      AND proc.proargtypes[0] IN (
          'text'::regtype,
          'character varying'::regtype
      )
      AND proc.proargtypes[1] IN (
          'smallint'::regtype,
          'integer'::regtype,
          'bigint'::regtype,
          'numeric'::regtype,
          'real'::regtype,
          'double precision'::regtype
      );

    IF available_signatures IS NULL THEN
        RAISE EXCEPTION
            'No compatible two-argument public.add_game_playtime(text-like, numeric) RPC found. Existing signatures: %',
            COALESCE(
                (
                    SELECT string_agg(
                        proc.oid::regprocedure::text,
                        ', ' ORDER BY proc.oid::regprocedure::text
                    )
                    FROM pg_catalog.pg_proc AS proc
                    JOIN pg_catalog.pg_namespace AS ns
                        ON ns.oid = proc.pronamespace
                    WHERE ns.nspname = 'public'
                      AND proc.proname = 'add_game_playtime'
                ),
                'none'
            );
    END IF;
END;
$$;

CREATE TABLE IF NOT EXISTS public.daily_game_playtime (
    user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    game_id text NOT NULL,
    play_date date NOT NULL,
    playtime_seconds bigint NOT NULL CHECK (playtime_seconds > 0),
    PRIMARY KEY (user_id, game_id, play_date)
);

CREATE INDEX IF NOT EXISTS daily_game_playtime_by_date_game
    ON public.daily_game_playtime (play_date, game_id);

ALTER TABLE public.daily_game_playtime ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.daily_game_playtime FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.add_game_playtime_with_daily(
    p_game_id text,
    p_seconds integer
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    caller_id uuid := auth.uid();
    utc_play_date date := (statement_timestamp() AT TIME ZONE 'UTC')::date;
BEGIN
    IF caller_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required'
            USING ERRCODE = '42501';
    END IF;

    IF p_game_id IS NULL OR btrim(p_game_id) = '' THEN
        RAISE EXCEPTION 'A game ID is required'
            USING ERRCODE = '22023';
    END IF;

    IF p_seconds IS NULL OR p_seconds <= 0 THEN
        RAISE EXCEPTION 'Playtime seconds must be positive'
            USING ERRCODE = '22023';
    END IF;

    PERFORM public.add_game_playtime(p_game_id, p_seconds);

    INSERT INTO public.daily_game_playtime AS existing (
        user_id,
        game_id,
        play_date,
        playtime_seconds
    )
    VALUES (
        caller_id,
        p_game_id,
        utc_play_date,
        p_seconds
    )
    ON CONFLICT (user_id, game_id, play_date)
    DO UPDATE SET
        playtime_seconds =
            existing.playtime_seconds + EXCLUDED.playtime_seconds;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_daily_playtime_leaderboard(
    p_game_id text DEFAULT NULL,
    p_limit integer DEFAULT 50
)
RETURNS TABLE (
    user_id uuid,
    username text,
    playtime_seconds bigint
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
    WITH daily_totals AS (
        SELECT
            daily.user_id,
            sum(daily.playtime_seconds) AS playtime_seconds
        FROM public.daily_game_playtime AS daily
        WHERE daily.play_date = (statement_timestamp() AT TIME ZONE 'UTC')::date
          AND (p_game_id IS NULL OR daily.game_id = p_game_id)
        GROUP BY daily.user_id
    )
    SELECT
        totals.user_id,
        COALESCE(
            NULLIF(btrim(users.raw_user_meta_data ->> 'username'), ''),
            NULLIF(split_part(COALESCE(users.email, ''), '@', 1), ''),
            'User'
        ) AS username,
        totals.playtime_seconds
    FROM daily_totals AS totals
    LEFT JOIN auth.users AS users
        ON users.id = totals.user_id
    ORDER BY totals.playtime_seconds DESC, username
    LIMIT LEAST(GREATEST(COALESCE(p_limit, 50), 1), 1000);
$$;

CREATE OR REPLACE FUNCTION public.get_daily_game_playtime_leaderboard(
    p_limit integer DEFAULT 1000
)
RETURNS TABLE (
    game_id text,
    playtime_seconds bigint
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
    SELECT
        daily.game_id,
        sum(daily.playtime_seconds) AS playtime_seconds
    FROM public.daily_game_playtime AS daily
    WHERE daily.play_date = (statement_timestamp() AT TIME ZONE 'UTC')::date
    GROUP BY daily.game_id
    ORDER BY playtime_seconds DESC, daily.game_id
    LIMIT LEAST(GREATEST(COALESCE(p_limit, 1000), 1), 1000);
$$;

CREATE OR REPLACE FUNCTION public.get_daily_game_players_playtime(
    p_game_id text
)
RETURNS TABLE (
    user_id uuid,
    username text,
    playtime_seconds bigint
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
    SELECT
        daily.user_id,
        COALESCE(
            NULLIF(btrim(users.raw_user_meta_data ->> 'username'), ''),
            NULLIF(split_part(COALESCE(users.email, ''), '@', 1), ''),
            'User'
        ) AS username,
        daily.playtime_seconds
    FROM public.daily_game_playtime AS daily
    LEFT JOIN auth.users AS users
        ON users.id = daily.user_id
    WHERE daily.play_date = (statement_timestamp() AT TIME ZONE 'UTC')::date
      AND daily.game_id = p_game_id
    ORDER BY daily.playtime_seconds DESC, username
    LIMIT 1000;
$$;

REVOKE ALL ON FUNCTION public.add_game_playtime_with_daily(text, integer)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_daily_playtime_leaderboard(text, integer)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_daily_game_playtime_leaderboard(integer)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_daily_game_players_playtime(text)
    FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.add_game_playtime_with_daily(text, integer)
    TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_daily_playtime_leaderboard(text, integer)
    TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_daily_game_playtime_leaderboard(integer)
    TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_daily_game_players_playtime(text)
    TO anon, authenticated;

COMMIT;
