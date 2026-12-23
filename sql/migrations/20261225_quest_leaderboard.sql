BEGIN;

CREATE OR REPLACE FUNCTION public.get_quest_leaderboard()
RETURNS TABLE (
    user_id uuid,
    username text,
    daily_count bigint,
    weekly_count bigint,
    monthly_count bigint,
    points bigint
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
    WITH completed_quests AS (
        SELECT
            assigned.user_id,
            count(*) FILTER (
                WHERE assigned.quest_period = 'daily'
            ) AS daily_count,
            count(*) FILTER (
                WHERE assigned.quest_period = 'weekly'
            ) AS weekly_count,
            count(*) FILTER (
                WHERE assigned.quest_period = 'monthly'
            ) AS monthly_count
        FROM public.user_quests AS assigned
        WHERE assigned.completed_at IS NOT NULL
        GROUP BY assigned.user_id
    ),
    totals AS (
        SELECT
            completed.user_id,
            completed.daily_count,
            completed.weekly_count,
            completed.monthly_count,
            completed.daily_count
                + completed.weekly_count * 5
                + completed.monthly_count * 10 AS points
        FROM completed_quests AS completed
    )
    SELECT
        totals.user_id,
        COALESCE(
            NULLIF(btrim(account.raw_user_meta_data ->> 'username'), ''),
            NULLIF(btrim(account.raw_user_meta_data ->> 'display_name'), ''),
            'Player'
        )::text AS username,
        totals.daily_count,
        totals.weekly_count,
        totals.monthly_count,
        totals.points
    FROM totals
    JOIN auth.users AS account
        ON account.id = totals.user_id
    ORDER BY
        totals.points DESC,
        lower(COALESCE(
            NULLIF(btrim(account.raw_user_meta_data ->> 'username'), ''),
            NULLIF(btrim(account.raw_user_meta_data ->> 'display_name'), ''),
            'Player'
        )),
        totals.user_id
    LIMIT 100;
$$;

REVOKE ALL ON FUNCTION public.get_quest_leaderboard()
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_quest_leaderboard()
    TO anon, authenticated;

COMMIT;
