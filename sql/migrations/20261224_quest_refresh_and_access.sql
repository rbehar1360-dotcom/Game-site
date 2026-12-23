BEGIN;

UPDATE public.user_quest_settings
SET auto_assign_enabled = false,
    updated_at = statement_timestamp()
WHERE singleton;

DELETE FROM public.user_quests;
DELETE FROM public.quest_templates;
DELETE FROM public.user_quest_like_progress;
DELETE FROM public.user_quest_playtime_state;

ALTER TABLE public.quest_templates
    ADD COLUMN IF NOT EXISTS game_id text
        REFERENCES public.quest_valid_games (game_id);
ALTER TABLE public.user_quests
    ADD COLUMN IF NOT EXISTS quest_game_id text
        REFERENCES public.quest_valid_games (game_id);
ALTER TABLE public.user_quests
    ADD COLUMN IF NOT EXISTS revoked_at timestamptz;

ALTER TABLE public.quest_templates
    DROP CONSTRAINT IF EXISTS quest_templates_metric_check;
ALTER TABLE public.quest_templates
    ADD CONSTRAINT quest_templates_metric_check CHECK (
        metric IN (
            'play_game_minutes',
            'like_games',
            'play_different_games',
            'message_people',
            'message_owner'
        )
    );
ALTER TABLE public.quest_templates
    ADD CONSTRAINT quest_templates_game_objective_check CHECK (
        (metric = 'play_game_minutes' OR game_id IS NULL)
        AND (metric <> 'message_owner' OR target = 1)
    );

ALTER TABLE public.user_quests
    DROP CONSTRAINT IF EXISTS user_quests_quest_metric_check;
ALTER TABLE public.user_quests
    ADD CONSTRAINT user_quests_quest_metric_check CHECK (
        quest_metric IN (
            'play_game_minutes',
            'like_games',
            'play_different_games',
            'message_people',
            'message_owner'
        )
    );
ALTER TABLE public.user_quests
    ADD CONSTRAINT user_quests_game_objective_check CHECK (
        (quest_metric = 'play_game_minutes' AND quest_game_id IS NOT NULL)
        OR (quest_metric <> 'play_game_minutes' AND quest_game_id IS NULL)
    );
ALTER TABLE public.user_quests
    ADD CONSTRAINT user_quests_owner_message_target_check CHECK (
        quest_metric <> 'message_owner' OR quest_target = 1
    );

CREATE TABLE IF NOT EXISTS public.user_quest_access (
    user_id uuid PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
    access_enabled boolean NOT NULL DEFAULT true,
    updated_at timestamptz NOT NULL DEFAULT statement_timestamp()
);

CREATE TABLE IF NOT EXISTS public.user_quest_game_progress (
    user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    period text NOT NULL CHECK (period IN ('daily', 'weekly', 'monthly')),
    period_start date NOT NULL,
    game_id text NOT NULL REFERENCES public.quest_valid_games (game_id),
    recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    PRIMARY KEY (user_id, period, period_start, game_id)
);

CREATE TABLE IF NOT EXISTS public.user_quest_message_progress (
    user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    period text NOT NULL CHECK (period IN ('daily', 'weekly', 'monthly')),
    period_start date NOT NULL,
    recipient_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    PRIMARY KEY (user_id, period, period_start, recipient_id)
);

ALTER TABLE public.user_quest_access ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_quest_game_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_quest_message_progress ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.user_quest_access FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.user_quest_game_progress FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.user_quest_message_progress FROM PUBLIC, anon, authenticated;

INSERT INTO public.quest_templates (
    period, title, description, metric, target, reward, game_id
)
VALUES
    ('daily', 'Play {game}', 'Play {game} for 10 minutes.', 'play_game_minutes', 10, 5, NULL),
    ('daily', 'Play {game}', 'Play {game} for 15 minutes.', 'play_game_minutes', 15, 5, NULL),
    ('daily', 'Play {game}', 'Play {game} for 20 minutes.', 'play_game_minutes', 20, 5, NULL),
    ('daily', 'Play {game}', 'Play {game} for 25 minutes.', 'play_game_minutes', 25, 5, NULL),
    ('daily', 'Play {game}', 'Play {game} for 30 minutes.', 'play_game_minutes', 30, 5, NULL),
    ('daily', 'Share the love', 'Like 3 different games today.', 'like_games', 3, 5, NULL),
    ('daily', 'Game fan', 'Like 5 different games today.', 'like_games', 5, 5, NULL),
    ('daily', 'Take a tour', 'Play 2 different games today.', 'play_different_games', 2, 5, NULL),
    ('daily', 'Say hello', 'Message 2 different players today.', 'message_people', 2, 5, NULL),
    ('daily', 'Leave a note', 'Send the owner a message today.', 'message_owner', 1, 5, NULL),

    ('weekly', 'Play {game}', 'Play {game} for 45 minutes this week.', 'play_game_minutes', 45, 25, NULL),
    ('weekly', 'Play {game}', 'Play {game} for 60 minutes this week.', 'play_game_minutes', 60, 25, NULL),
    ('weekly', 'Play {game}', 'Play {game} for 90 minutes this week.', 'play_game_minutes', 90, 25, NULL),
    ('weekly', 'Play {game}', 'Play {game} for 120 minutes this week.', 'play_game_minutes', 120, 25, NULL),
    ('weekly', 'Play {game}', 'Play {game} for 180 minutes this week.', 'play_game_minutes', 180, 25, NULL),
    ('weekly', 'Game appreciator', 'Like 8 different games this week.', 'like_games', 8, 25, NULL),
    ('weekly', 'Collector', 'Like 12 different games this week.', 'like_games', 12, 25, NULL),
    ('weekly', 'Explore the hub', 'Play 4 different games this week.', 'play_different_games', 4, 25, NULL),
    ('weekly', 'Make new friends', 'Message 3 different players this week.', 'message_people', 3, 25, NULL),
    ('weekly', 'Check in with the owner', 'Send the owner a message this week.', 'message_owner', 1, 25, NULL),

    ('monthly', 'Play {game}', 'Play {game} for 180 minutes this month.', 'play_game_minutes', 180, 100, NULL),
    ('monthly', 'Play {game}', 'Play {game} for 300 minutes this month.', 'play_game_minutes', 300, 100, NULL),
    ('monthly', 'Play {game}', 'Play {game} for 450 minutes this month.', 'play_game_minutes', 450, 100, NULL),
    ('monthly', 'Play {game}', 'Play {game} for 600 minutes this month.', 'play_game_minutes', 600, 100, NULL),
    ('monthly', 'Play {game}', 'Play {game} for 900 minutes this month.', 'play_game_minutes', 900, 100, NULL),
    ('monthly', 'Like a lot', 'Like 20 different games this month.', 'like_games', 20, 100, NULL),
    ('monthly', 'Super fan', 'Like 30 different games this month.', 'like_games', 30, 100, NULL),
    ('monthly', 'Try something new', 'Play 8 different games this month.', 'play_different_games', 8, 100, NULL),
    ('monthly', 'Community regular', 'Message 5 different players this month.', 'message_people', 5, 100, NULL),
    ('monthly', 'Send feedback', 'Send the owner a message this month.', 'message_owner', 1, 100, NULL);

DROP FUNCTION IF EXISTS public.get_my_quests();
DROP FUNCTION IF EXISTS public.admin_list_quest_templates();
DROP FUNCTION IF EXISTS public.admin_list_quest_assignments(uuid);
DROP FUNCTION IF EXISTS public.admin_save_quest_template(
    uuid, text, text, text, text, integer, integer, boolean
);

CREATE OR REPLACE FUNCTION public.assign_random_quests(
    p_user_id uuid,
    p_period text
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    current_period_start date;
    assigned_count integer;
    has_access boolean;
BEGIN
    IF p_user_id IS NULL
       OR p_period IS NULL
       OR p_period NOT IN ('daily', 'weekly', 'monthly') THEN
        RAISE EXCEPTION 'A valid user and quest period are required'
            USING ERRCODE = '22023';
    END IF;

    PERFORM 1
    FROM auth.users AS account
    WHERE account.id = p_user_id
    FOR UPDATE;

    SELECT COALESCE(access.access_enabled, true)
    INTO has_access
    FROM public.user_quest_access AS access
    WHERE access.user_id = p_user_id;
    IF NOT FOUND THEN
        has_access := true;
    END IF;
    IF NOT has_access THEN
        RAISE EXCEPTION 'Quest access is disabled for this account'
            USING ERRCODE = '42501';
    END IF;

    current_period_start := public.quest_period_start(p_period);

    UPDATE public.user_quests
    SET revoked_at = statement_timestamp()
    WHERE user_id = p_user_id
      AND period_start = current_period_start
      AND completed_at IS NULL
      AND claimed_at IS NULL
      AND revoked_at IS NULL;

    WITH candidates AS (
        SELECT
            template.id,
            template.period,
            template.title,
            template.description,
            template.metric,
            template.target,
            template.reward,
            CASE
                WHEN template.metric = 'play_game_minutes' THEN CASE
                    WHEN template.game_id IS NOT NULL THEN CASE
                        WHEN NOT EXISTS (
                            SELECT 1
                            FROM public.user_quests AS existing_game
                            WHERE existing_game.user_id = p_user_id
                              AND existing_game.quest_game_id = template.game_id
                              AND (
                                  (
                                      existing_game.revoked_at IS NULL
                                      AND existing_game.period_start =
                                          public.quest_period_start(existing_game.quest_period)
                                  )
                                  OR existing_game.period_start = current_period_start
                              )
                        ) THEN template.game_id
                        ELSE NULL
                    END
                    ELSE (
                        SELECT valid_game.game_id
                        FROM public.quest_valid_games AS valid_game
                        WHERE NOT EXISTS (
                            SELECT 1
                            FROM public.user_quests AS existing_game
                            WHERE existing_game.user_id = p_user_id
                              AND existing_game.quest_game_id = valid_game.game_id
                              AND (
                                  (
                                      existing_game.revoked_at IS NULL
                                      AND existing_game.period_start =
                                          public.quest_period_start(existing_game.quest_period)
                                  )
                                  OR existing_game.period_start = current_period_start
                              )
                        )
                        ORDER BY random()
                        LIMIT 1
                    )
                END
                ELSE NULL
            END AS assigned_game_id
        FROM public.quest_templates AS template
        WHERE template.period = p_period
          AND template.active
    ),
    eligible AS (
        SELECT
            candidate.*,
            CASE
                WHEN candidate.metric = 'play_game_minutes'
                    THEN candidate.metric || ':' || candidate.assigned_game_id
                ELSE candidate.metric
            END AS objective_key
        FROM candidates AS candidate
        WHERE (
            candidate.metric <> 'play_game_minutes'
            OR candidate.assigned_game_id IS NOT NULL
        )
          AND (
              candidate.metric <> 'play_game_minutes'
              OR NOT EXISTS (
                  SELECT 1
                  FROM public.user_quests AS previous
                  WHERE previous.user_id = p_user_id
                    AND previous.quest_metric = 'play_game_minutes'
                    AND previous.quest_game_id = candidate.assigned_game_id
                    AND previous.period_start >= current_period_start - CASE p_period
                        WHEN 'daily' THEN 7
                        WHEN 'weekly' THEN 7
                        ELSE 31
                    END
                    AND previous.period_start < current_period_start
              )
          )
          AND NOT EXISTS (
              SELECT 1
              FROM public.user_quests AS active
              WHERE active.user_id = p_user_id
                AND active.revoked_at IS NULL
                AND active.period_start =
                    public.quest_period_start(active.quest_period)
                AND active.quest_metric = 'play_game_minutes'
                AND candidate.metric = 'play_game_minutes'
                AND active.quest_game_id = candidate.assigned_game_id
          )
          AND NOT EXISTS (
              SELECT 1
              FROM public.user_quests AS already_assigned
              WHERE already_assigned.user_id = p_user_id
                AND already_assigned.template_id = candidate.id
                AND already_assigned.period_start = current_period_start
          )
    ),
    unique_objectives AS (
        SELECT DISTINCT ON (eligible.objective_key)
            eligible.*
        FROM eligible
        ORDER BY eligible.objective_key, random()
    ),
    selected AS (
        SELECT *
        FROM unique_objectives
        ORDER BY random()
        LIMIT 3
    )
    INSERT INTO public.user_quests (
        user_id,
        template_id,
        quest_period,
        quest_title,
        quest_description,
        quest_metric,
        quest_target,
        quest_reward,
        quest_game_id,
        period_start
    )
    SELECT
        p_user_id,
        selected.id,
        selected.period,
        selected.title,
        selected.description,
        selected.metric,
        selected.target,
        selected.reward,
        selected.assigned_game_id,
        current_period_start
    FROM selected
    ON CONFLICT (user_id, template_id, period_start) DO NOTHING;

    GET DIAGNOSTICS assigned_count = ROW_COUNT;
    RETURN assigned_count;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_my_quests()
RETURNS TABLE (
    id uuid,
    period text,
    title text,
    description text,
    metric text,
    target integer,
    progress integer,
    reward integer,
    period_end date,
    completed_at timestamptz,
    claimed_at timestamptz,
    game_id text
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    caller_id uuid := auth.uid();
    period_name text;
    setting_enabled boolean;
    access_enabled boolean;
BEGIN
    IF caller_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required'
            USING ERRCODE = '42501';
    END IF;

    SELECT COALESCE(access.access_enabled, true)
    INTO access_enabled
    FROM public.user_quest_access AS access
    WHERE access.user_id = caller_id;
    IF NOT FOUND THEN
        access_enabled := true;
    END IF;
    IF NOT access_enabled THEN
        RETURN;
    END IF;

    SELECT settings.auto_assign_enabled
    INTO setting_enabled
    FROM public.user_quest_settings AS settings
    WHERE settings.singleton;

    IF COALESCE(setting_enabled, false) THEN
        FOREACH period_name IN ARRAY ARRAY['daily', 'weekly', 'monthly']
        LOOP
            IF NOT EXISTS (
                SELECT 1
                FROM public.user_quests AS assigned
                WHERE assigned.user_id = caller_id
                  AND assigned.period_start = public.quest_period_start(period_name)
                  AND assigned.revoked_at IS NULL
            ) THEN
                PERFORM public.assign_random_quests(caller_id, period_name);
            END IF;
        END LOOP;
    END IF;

    RETURN QUERY
    SELECT
        assigned.id,
        assigned.quest_period,
        assigned.quest_title,
        assigned.quest_description,
        assigned.quest_metric,
        assigned.quest_target,
        CASE
            WHEN assigned.quest_metric = 'play_game_minutes'
                THEN LEAST(floor(assigned.progress / 60.0)::integer, assigned.quest_target)
            ELSE LEAST(assigned.progress, assigned.quest_target)
        END,
        assigned.quest_reward,
        CASE assigned.quest_period
            WHEN 'daily' THEN assigned.period_start + 1
            WHEN 'weekly' THEN assigned.period_start + 7
            WHEN 'monthly' THEN (assigned.period_start + INTERVAL '1 month')::date
        END,
        assigned.completed_at,
        assigned.claimed_at,
        assigned.quest_game_id
    FROM public.user_quests AS assigned
    WHERE assigned.user_id = caller_id
      AND assigned.period_start = public.quest_period_start(assigned.quest_period)
      AND assigned.revoked_at IS NULL
    ORDER BY
        CASE assigned.quest_period WHEN 'daily' THEN 1 WHEN 'weekly' THEN 2 ELSE 3 END,
        assigned.assigned_at,
        assigned.id;
END;
$$;

CREATE OR REPLACE FUNCTION public.track_quest_playtime(p_game_id text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    caller_id uuid := auth.uid();
    heartbeat_now timestamptz := statement_timestamp();
    previous_heartbeat timestamptz;
    previous_game_id text;
    elapsed_seconds integer;
    period_name text;
    current_period_start date;
    inserted_rows integer;
    has_access boolean;
BEGIN
    IF caller_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required'
            USING ERRCODE = '42501';
    END IF;
    IF p_game_id IS NULL OR char_length(btrim(p_game_id)) NOT BETWEEN 1 AND 100 THEN
        RAISE EXCEPTION 'A valid game ID is required'
            USING ERRCODE = '22023';
    END IF;

    SELECT COALESCE(access.access_enabled, true)
    INTO has_access
    FROM public.user_quest_access AS access
    WHERE access.user_id = caller_id;
    IF NOT FOUND THEN
        has_access := true;
    END IF;
    IF NOT has_access THEN
        RETURN;
    END IF;

    p_game_id := lower(btrim(p_game_id));
    IF NOT EXISTS (
        SELECT 1 FROM public.quest_valid_games AS valid_game
        WHERE valid_game.game_id = p_game_id
    ) THEN
        RAISE EXCEPTION 'This game is not in the quest game catalog'
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.user_quest_playtime_state (
        user_id, last_heartbeat_at, last_game_id
    )
    VALUES (caller_id, heartbeat_now, p_game_id)
    ON CONFLICT (user_id) DO NOTHING;

    SELECT state.last_heartbeat_at, state.last_game_id
    INTO previous_heartbeat, previous_game_id
    FROM public.user_quest_playtime_state AS state
    WHERE state.user_id = caller_id
    FOR UPDATE;

    heartbeat_now := clock_timestamp();
    UPDATE public.user_quest_playtime_state
    SET last_heartbeat_at = heartbeat_now,
        last_game_id = p_game_id
    WHERE user_id = caller_id;

    elapsed_seconds := floor(
        extract(epoch FROM heartbeat_now - previous_heartbeat)
    )::integer;
    IF elapsed_seconds < 10 OR elapsed_seconds > 30
       OR previous_game_id <> p_game_id THEN
        RETURN;
    END IF;

    elapsed_seconds := LEAST(elapsed_seconds, 20);
    FOREACH period_name IN ARRAY ARRAY['daily', 'weekly', 'monthly']
    LOOP
        current_period_start := public.quest_period_start(period_name, heartbeat_now);
        IF EXISTS (
            SELECT 1
            FROM public.user_quests AS assigned
            WHERE assigned.user_id = caller_id
              AND assigned.quest_period = period_name
              AND assigned.quest_metric = 'play_different_games'
              AND assigned.period_start = current_period_start
              AND assigned.revoked_at IS NULL
              AND assigned.claimed_at IS NULL
              AND assigned.progress < assigned.quest_target
        ) THEN
            INSERT INTO public.user_quest_game_progress (
                user_id, period, period_start, game_id
            )
            VALUES (caller_id, period_name, current_period_start, p_game_id)
            ON CONFLICT DO NOTHING;

            GET DIAGNOSTICS inserted_rows = ROW_COUNT;
            IF inserted_rows > 0 THEN
                UPDATE public.user_quests AS assigned
                SET progress = LEAST(assigned.quest_target, assigned.progress + 1),
                    completed_at = CASE
                        WHEN assigned.progress + 1 >= assigned.quest_target
                            THEN COALESCE(assigned.completed_at, heartbeat_now)
                        ELSE assigned.completed_at
                    END
                WHERE assigned.user_id = caller_id
                  AND assigned.quest_period = period_name
                  AND assigned.quest_metric = 'play_different_games'
                  AND assigned.period_start = current_period_start
                  AND assigned.revoked_at IS NULL
                  AND assigned.claimed_at IS NULL
                  AND assigned.progress < assigned.quest_target;
            END IF;
        END IF;
    END LOOP;

    UPDATE public.user_quests AS assigned
    SET progress = LEAST(assigned.quest_target * 60, assigned.progress + elapsed_seconds),
        completed_at = CASE
            WHEN assigned.progress + elapsed_seconds >= assigned.quest_target * 60
                THEN COALESCE(assigned.completed_at, heartbeat_now)
            ELSE assigned.completed_at
        END
    WHERE assigned.user_id = caller_id
      AND assigned.quest_metric = 'play_game_minutes'
      AND assigned.quest_game_id = p_game_id
      AND assigned.period_start =
          public.quest_period_start(assigned.quest_period, heartbeat_now)
      AND assigned.revoked_at IS NULL
      AND assigned.claimed_at IS NULL
      AND assigned.progress < assigned.quest_target * 60;
END;
$$;

CREATE OR REPLACE FUNCTION public.record_quest_like_progress()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    period_name text;
    current_period_start date;
    inserted_rows integer;
    action_user uuid := auth.uid();
BEGIN
    IF action_user IS NULL OR NEW.user_id IS NULL OR action_user <> NEW.user_id
       OR NEW.game_id IS NULL OR char_length(NEW.game_id) > 100
       OR NOT EXISTS (
           SELECT 1 FROM public.quest_valid_games AS valid_game
           WHERE valid_game.game_id = lower(btrim(NEW.game_id))
       ) THEN
        RETURN NEW;
    END IF;
    IF NOT COALESCE((
        SELECT access.access_enabled
        FROM public.user_quest_access AS access
        WHERE access.user_id = action_user
    ), true) THEN
        RETURN NEW;
    END IF;

    FOREACH period_name IN ARRAY ARRAY['daily', 'weekly', 'monthly']
    LOOP
        current_period_start := public.quest_period_start(period_name);
        IF NOT EXISTS (
            SELECT 1
            FROM public.user_quests AS assigned
            WHERE assigned.user_id = action_user
              AND assigned.quest_period = period_name
              AND assigned.quest_metric = 'like_games'
              AND assigned.period_start = current_period_start
              AND assigned.revoked_at IS NULL
              AND assigned.claimed_at IS NULL
              AND assigned.progress < assigned.quest_target
        ) THEN
            CONTINUE;
        END IF;

        INSERT INTO public.user_quest_like_progress (
            user_id, period, period_start, game_id
        )
        VALUES (
            action_user,
            period_name,
            current_period_start,
            lower(btrim(NEW.game_id))
        )
        ON CONFLICT DO NOTHING;

        GET DIAGNOSTICS inserted_rows = ROW_COUNT;
        IF inserted_rows > 0 THEN
            UPDATE public.user_quests AS assigned
            SET progress = LEAST(assigned.quest_target, assigned.progress + 1),
                completed_at = CASE
                    WHEN assigned.progress + 1 >= assigned.quest_target
                        THEN COALESCE(assigned.completed_at, statement_timestamp())
                    ELSE assigned.completed_at
                END
            WHERE assigned.user_id = action_user
              AND assigned.quest_period = period_name
              AND assigned.quest_metric = 'like_games'
              AND assigned.period_start = current_period_start
              AND assigned.revoked_at IS NULL
              AND assigned.claimed_at IS NULL
              AND assigned.progress < assigned.quest_target;
        END IF;
    END LOOP;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.record_quest_message_progress()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    period_name text;
    current_period_start date;
    inserted_rows integer;
    sender uuid := auth.uid();
    recipient_is_owner boolean;
BEGIN
    IF sender IS NULL OR NEW.sender_id IS NULL OR sender <> NEW.sender_id
       OR NEW.recipient_id IS NULL OR sender = NEW.recipient_id
       OR NEW.message IS NULL OR btrim(NEW.message) = '' THEN
        RETURN NEW;
    END IF;
    IF NOT COALESCE((
        SELECT access.access_enabled
        FROM public.user_quest_access AS access
        WHERE access.user_id = sender
    ), true) THEN
        RETURN NEW;
    END IF;

    SELECT EXISTS (
        SELECT 1
        FROM public.user_ranks AS ranked
        WHERE ranked.user_id = NEW.recipient_id
          AND ranked.rank = 'OWNER'
    )
    INTO recipient_is_owner;

    FOREACH period_name IN ARRAY ARRAY['daily', 'weekly', 'monthly']
    LOOP
        current_period_start := public.quest_period_start(period_name);

        IF recipient_is_owner AND EXISTS (
            SELECT 1
            FROM public.user_quests AS assigned
            WHERE assigned.user_id = sender
              AND assigned.quest_period = period_name
              AND assigned.quest_metric = 'message_owner'
              AND assigned.period_start = current_period_start
              AND assigned.revoked_at IS NULL
              AND assigned.claimed_at IS NULL
              AND assigned.progress < assigned.quest_target
        ) THEN
            INSERT INTO public.user_quest_message_progress (
                user_id, period, period_start, recipient_id
            )
            VALUES (sender, period_name, current_period_start, NEW.recipient_id)
            ON CONFLICT DO NOTHING;
            GET DIAGNOSTICS inserted_rows = ROW_COUNT;
            IF inserted_rows > 0 THEN
                UPDATE public.user_quests AS assigned
                SET progress = LEAST(assigned.quest_target, assigned.progress + 1),
                    completed_at = statement_timestamp()
                WHERE assigned.user_id = sender
                  AND assigned.quest_period = period_name
                  AND assigned.quest_metric = 'message_owner'
                  AND assigned.period_start = current_period_start
                  AND assigned.revoked_at IS NULL
                  AND assigned.claimed_at IS NULL
                  AND assigned.progress < assigned.quest_target;
            END IF;
        ELSIF NOT recipient_is_owner AND EXISTS (
            SELECT 1
            FROM public.user_quests AS assigned
            WHERE assigned.user_id = sender
              AND assigned.quest_period = period_name
              AND assigned.quest_metric = 'message_people'
              AND assigned.period_start = current_period_start
              AND assigned.revoked_at IS NULL
              AND assigned.claimed_at IS NULL
              AND assigned.progress < assigned.quest_target
        ) THEN
            INSERT INTO public.user_quest_message_progress (
                user_id, period, period_start, recipient_id
            )
            VALUES (sender, period_name, current_period_start, NEW.recipient_id)
            ON CONFLICT DO NOTHING;
            GET DIAGNOSTICS inserted_rows = ROW_COUNT;
            IF inserted_rows > 0 THEN
                UPDATE public.user_quests AS assigned
                SET progress = LEAST(assigned.quest_target, assigned.progress + 1),
                    completed_at = CASE
                        WHEN assigned.progress + 1 >= assigned.quest_target
                            THEN COALESCE(assigned.completed_at, statement_timestamp())
                        ELSE assigned.completed_at
                    END
                WHERE assigned.user_id = sender
                  AND assigned.quest_period = period_name
                  AND assigned.quest_metric = 'message_people'
                  AND assigned.period_start = current_period_start
                  AND assigned.revoked_at IS NULL
                  AND assigned.claimed_at IS NULL
                  AND assigned.progress < assigned.quest_target;
            END IF;
        END IF;
    END LOOP;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS quest_message_progress_after_insert ON public.private_messages;
CREATE TRIGGER quest_message_progress_after_insert
AFTER INSERT ON public.private_messages
FOR EACH ROW
EXECUTE FUNCTION public.record_quest_message_progress();

CREATE OR REPLACE FUNCTION public.claim_quest_reward(p_quest_id uuid)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    caller_id uuid := auth.uid();
    reward_amount integer;
BEGIN
    IF caller_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required'
            USING ERRCODE = '42501';
    END IF;

    UPDATE public.user_quests AS assigned
    SET claimed_at = statement_timestamp()
    WHERE assigned.id = p_quest_id
      AND assigned.user_id = caller_id
      AND assigned.period_start = public.quest_period_start(assigned.quest_period)
      AND assigned.completed_at IS NOT NULL
      AND assigned.claimed_at IS NULL
      AND assigned.revoked_at IS NULL
      AND assigned.progress >= CASE
          WHEN assigned.quest_metric = 'play_game_minutes'
              THEN assigned.quest_target * 60
          ELSE assigned.quest_target
      END
    RETURNING assigned.quest_reward INTO reward_amount;

    IF reward_amount IS NULL THEN
        RAISE EXCEPTION 'Quest is not complete, expired, revoked, or already claimed'
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.user_coins AS balance (user_id, coins)
    VALUES (caller_id, reward_amount)
    ON CONFLICT (user_id)
    DO UPDATE SET coins = COALESCE(balance.coins, 0) + EXCLUDED.coins;
    RETURN reward_amount;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_list_quest_templates()
RETURNS TABLE (
    id uuid,
    period text,
    title text,
    description text,
    metric text,
    target integer,
    reward integer,
    active boolean,
    game_id text
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    RETURN QUERY
    SELECT template.id, template.period, template.title, template.description,
           template.metric, template.target, template.reward, template.active,
           template.game_id
    FROM public.quest_templates AS template
    ORDER BY
        CASE template.period WHEN 'daily' THEN 1 WHEN 'weekly' THEN 2 ELSE 3 END,
        template.created_at,
        template.title;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_save_quest_template(
    p_template_id uuid,
    p_period text,
    p_title text,
    p_description text,
    p_metric text,
    p_target integer,
    p_reward integer,
    p_active boolean,
    p_game_id text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
    saved_id uuid;
    normalized_game_id text := NULLIF(lower(btrim(p_game_id)), '');
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    IF p_period IS NULL OR p_period NOT IN ('daily', 'weekly', 'monthly')
       OR p_metric IS NULL OR p_metric NOT IN (
           'play_game_minutes', 'like_games', 'play_different_games',
           'message_people', 'message_owner'
       )
       OR p_target IS NULL OR p_target NOT BETWEEN 1 AND 10000
       OR p_reward IS NULL
       OR (p_period = 'daily' AND p_reward NOT BETWEEN 1 AND 5)
       OR (p_period = 'weekly' AND p_reward NOT BETWEEN 1 AND 25)
       OR (p_period = 'monthly' AND p_reward NOT BETWEEN 1 AND 100)
       OR p_title IS NULL OR char_length(btrim(p_title)) NOT BETWEEN 1 AND 80
       OR p_description IS NULL OR char_length(btrim(p_description)) NOT BETWEEN 1 AND 240
       OR p_active IS NULL
       OR (p_metric <> 'play_game_minutes' AND normalized_game_id IS NOT NULL)
       OR (p_metric = 'message_owner' AND p_target <> 1)
       OR (
           normalized_game_id IS NOT NULL
           AND NOT EXISTS (
               SELECT 1 FROM public.quest_valid_games AS valid_game
               WHERE valid_game.game_id = normalized_game_id
           )
       ) THEN
        RAISE EXCEPTION 'Quest values are invalid or exceed the period reward limit'
            USING ERRCODE = '22023';
    END IF;

    IF p_template_id IS NULL THEN
        INSERT INTO public.quest_templates (
            period, title, description, metric, target, reward, active, game_id
        )
        VALUES (
            p_period, btrim(p_title), btrim(p_description), p_metric,
            p_target, p_reward, p_active, normalized_game_id
        )
        RETURNING id INTO saved_id;
    ELSE
        UPDATE public.quest_templates
        SET period = p_period,
            title = btrim(p_title),
            description = btrim(p_description),
            metric = p_metric,
            target = p_target,
            reward = p_reward,
            active = p_active,
            game_id = normalized_game_id,
            updated_at = statement_timestamp()
        WHERE id = p_template_id
        RETURNING id INTO saved_id;
        IF saved_id IS NULL THEN
            RAISE EXCEPTION 'Quest template not found' USING ERRCODE = '22023';
        END IF;
    END IF;
    RETURN saved_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_list_quest_assignments(p_user_id uuid DEFAULT NULL)
RETURNS TABLE (
    id uuid,
    user_id uuid,
    username text,
    period text,
    title text,
    description text,
    metric text,
    target integer,
    progress integer,
    reward integer,
    period_start date,
    completed_at timestamptz,
    claimed_at timestamptz,
    game_id text,
    revoked_at timestamptz,
    access_enabled boolean
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    RETURN QUERY
    SELECT assigned.id, assigned.user_id,
           COALESCE(
               NULLIF(btrim(account.raw_user_meta_data ->> 'username'), ''),
               NULLIF(btrim(account.raw_user_meta_data ->> 'display_name'), ''),
               'Player'
           )::text,
           assigned.quest_period, assigned.quest_title, assigned.quest_description,
           assigned.quest_metric, assigned.quest_target,
           CASE
               WHEN assigned.quest_metric = 'play_game_minutes'
                   THEN floor(assigned.progress / 60.0)::integer
               ELSE assigned.progress
           END,
           assigned.quest_reward,
           assigned.period_start, assigned.completed_at, assigned.claimed_at,
           assigned.quest_game_id, assigned.revoked_at,
           COALESCE(access.access_enabled, true)
    FROM public.user_quests AS assigned
    JOIN auth.users AS account ON account.id = assigned.user_id
    LEFT JOIN public.user_quest_access AS access
        ON access.user_id = assigned.user_id
    WHERE p_user_id IS NULL OR assigned.user_id = p_user_id
    ORDER BY assigned.period_start DESC, assigned.assigned_at DESC
    LIMIT 5000;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_list_user_quest_access()
RETURNS TABLE (
    user_id uuid,
    username text,
    access_enabled boolean
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    RETURN QUERY
    SELECT account.id,
           COALESCE(
               NULLIF(btrim(account.raw_user_meta_data ->> 'username'), ''),
               NULLIF(btrim(account.raw_user_meta_data ->> 'display_name'), ''),
               'Player'
           )::text,
           COALESCE(access.access_enabled, true)
    FROM auth.users AS account
    LEFT JOIN public.user_quest_access AS access
        ON access.user_id = account.id
    ORDER BY lower(COALESCE(
        NULLIF(btrim(account.raw_user_meta_data ->> 'username'), ''),
        NULLIF(btrim(account.raw_user_meta_data ->> 'display_name'), ''),
        'Player'
    ));
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_set_user_quest_access(
    p_user_ids uuid[],
    p_enabled boolean
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    changed_users integer;
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    IF p_enabled IS NULL THEN
        RAISE EXCEPTION 'An access setting is required' USING ERRCODE = '22023';
    END IF;
    IF p_user_ids IS NOT NULL AND (
        cardinality(p_user_ids) = 0
        OR array_position(p_user_ids, NULL) IS NOT NULL
        OR (
            SELECT count(DISTINCT selected.user_id)
            FROM unnest(p_user_ids) AS selected(user_id)
        ) <> cardinality(p_user_ids)
        OR (
            SELECT count(*)
            FROM auth.users AS account
            WHERE account.id = ANY(p_user_ids)
        ) <> cardinality(p_user_ids)
    ) THEN
        RAISE EXCEPTION 'Select valid, unique player accounts'
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.user_quest_access AS current_access (
        user_id, access_enabled, updated_at
    )
    SELECT account.id, p_enabled, statement_timestamp()
    FROM auth.users AS account
    WHERE p_user_ids IS NULL OR account.id = ANY(p_user_ids)
    ON CONFLICT (user_id)
    DO UPDATE SET
        access_enabled = EXCLUDED.access_enabled,
        updated_at = statement_timestamp()
    WHERE current_access.access_enabled IS DISTINCT FROM EXCLUDED.access_enabled;

    GET DIAGNOSTICS changed_users = ROW_COUNT;

    IF NOT p_enabled THEN
        UPDATE public.user_quests AS assigned
        SET revoked_at = statement_timestamp()
        WHERE assigned.revoked_at IS NULL
          AND assigned.claimed_at IS NULL
          AND (
              p_user_ids IS NULL
              OR assigned.user_id = ANY(p_user_ids)
          );
    END IF;
    RETURN changed_users;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_set_quest_auto_assignment(p_enabled boolean)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    IF p_enabled IS NULL THEN
        RAISE EXCEPTION 'A setting value is required' USING ERRCODE = '22023';
    END IF;
    UPDATE public.user_quest_settings
    SET auto_assign_enabled = p_enabled,
        updated_at = statement_timestamp()
    WHERE singleton;
    RETURN p_enabled;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_get_quest_auto_assignment()
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
    setting_enabled boolean;
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    SELECT settings.auto_assign_enabled INTO setting_enabled
    FROM public.user_quest_settings AS settings
    WHERE settings.singleton;
    RETURN COALESCE(setting_enabled, false);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_assign_random_quests(
    p_user_id uuid,
    p_period text
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    IF p_user_id IS NULL OR NOT EXISTS (
        SELECT 1 FROM auth.users AS account WHERE account.id = p_user_id
    ) THEN
        RAISE EXCEPTION 'A valid user is required' USING ERRCODE = '22023';
    END IF;
    IF p_period IS NULL OR p_period NOT IN ('daily', 'weekly', 'monthly') THEN
        RAISE EXCEPTION 'Invalid quest period' USING ERRCODE = '22023';
    END IF;
    RETURN public.assign_random_quests(p_user_id, p_period);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_delete_quest_assignment(p_quest_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    UPDATE public.user_quests
    SET revoked_at = statement_timestamp()
    WHERE id = p_quest_id
      AND claimed_at IS NULL
      AND revoked_at IS NULL;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Quest not found, already removed, or reward already claimed'
            USING ERRCODE = '22023';
    END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.assign_random_quests(uuid, text)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.record_quest_like_progress()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.record_quest_message_progress()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_my_quests()
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.track_quest_playtime(text)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.claim_quest_reward(uuid)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_list_quest_templates()
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_save_quest_template(uuid, text, text, text, text, integer, integer, boolean, text)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_list_quest_assignments(uuid)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_list_user_quest_access()
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_set_user_quest_access(uuid[], boolean)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_set_quest_auto_assignment(boolean)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_get_quest_auto_assignment()
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_assign_random_quests(uuid, text)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_delete_quest_assignment(uuid)
    FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.get_my_quests() TO authenticated;
GRANT EXECUTE ON FUNCTION public.track_quest_playtime(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.claim_quest_reward(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_quest_templates() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_save_quest_template(uuid, text, text, text, text, integer, integer, boolean, text)
    TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_quest_assignments(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_user_quest_access() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_user_quest_access(uuid[], boolean)
    TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_quest_auto_assignment(boolean)
    TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_quest_auto_assignment()
    TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_assign_random_quests(uuid, text)
    TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_delete_quest_assignment(uuid)
    TO authenticated;

COMMIT;
