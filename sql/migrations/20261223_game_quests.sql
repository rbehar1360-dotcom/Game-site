BEGIN;

CREATE TABLE IF NOT EXISTS public.quest_templates (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    period text NOT NULL CHECK (period IN ('daily', 'weekly', 'monthly')),
    title text NOT NULL CHECK (char_length(btrim(title)) BETWEEN 1 AND 80),
    description text NOT NULL CHECK (char_length(btrim(description)) BETWEEN 1 AND 240),
    metric text NOT NULL CHECK (metric IN ('play_minutes', 'like_games')),
    target integer NOT NULL CHECK (target BETWEEN 1 AND 10000),
    reward integer NOT NULL CHECK (
        (period = 'daily' AND reward BETWEEN 1 AND 5)
        OR (period = 'weekly' AND reward BETWEEN 1 AND 25)
        OR (period = 'monthly' AND reward BETWEEN 1 AND 100)
    ),
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT statement_timestamp()
);

CREATE TABLE IF NOT EXISTS public.user_quests (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    template_id uuid NOT NULL REFERENCES public.quest_templates (id) ON DELETE RESTRICT,
    quest_period text NOT NULL CHECK (quest_period IN ('daily', 'weekly', 'monthly')),
    quest_title text NOT NULL,
    quest_description text NOT NULL,
    quest_metric text NOT NULL CHECK (quest_metric IN ('play_minutes', 'like_games')),
    quest_target integer NOT NULL CHECK (quest_target BETWEEN 1 AND 10000),
    quest_reward integer NOT NULL CHECK (
        (quest_period = 'daily' AND quest_reward BETWEEN 1 AND 5)
        OR (quest_period = 'weekly' AND quest_reward BETWEEN 1 AND 25)
        OR (quest_period = 'monthly' AND quest_reward BETWEEN 1 AND 100)
    ),
    period_start date NOT NULL,
    progress integer NOT NULL DEFAULT 0 CHECK (progress >= 0),
    completed_at timestamptz,
    claimed_at timestamptz,
    assigned_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    UNIQUE (user_id, template_id, period_start)
);

CREATE INDEX IF NOT EXISTS user_quests_user_period_idx
    ON public.user_quests (user_id, period_start);

CREATE TABLE IF NOT EXISTS public.user_quest_settings (
    singleton boolean PRIMARY KEY DEFAULT true CHECK (singleton),
    auto_assign_enabled boolean NOT NULL DEFAULT false,
    updated_at timestamptz NOT NULL DEFAULT statement_timestamp()
);

INSERT INTO public.user_quest_settings (singleton, auto_assign_enabled)
VALUES (true, false)
ON CONFLICT (singleton) DO NOTHING;

CREATE TABLE IF NOT EXISTS public.user_quest_playtime_state (
    user_id uuid PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
    last_heartbeat_at timestamptz NOT NULL,
    last_game_id text NOT NULL
);

CREATE TABLE IF NOT EXISTS public.user_quest_like_progress (
    user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    period text NOT NULL CHECK (period IN ('daily', 'weekly', 'monthly')),
    period_start date NOT NULL,
    game_id text NOT NULL,
    recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    PRIMARY KEY (user_id, period, period_start, game_id)
);

CREATE TABLE IF NOT EXISTS public.quest_valid_games (
    game_id text PRIMARY KEY
);

ALTER TABLE public.quest_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_quests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_quest_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_quest_playtime_state ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_quest_like_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quest_valid_games ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.quest_templates FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.user_quests FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.user_quest_settings FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.user_quest_playtime_state FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.user_quest_like_progress FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.quest_valid_games FROM PUBLIC, anon, authenticated;

-- Keep this allowlist aligned with the homepage game cards. It prevents fake game IDs
-- inserted directly through the public likes API from advancing like quests.
INSERT INTO public.quest_valid_games (game_id)
SELECT DISTINCT lower(btrim(game_id))
FROM regexp_split_to_table(regexp_replace($games$
15-puzzle,2048,60Seconds,ADifficultGameAboutClimbing,adofai,AdventureCapitalist,AngryBirds,AngryBirds2,AnimalCrossing,AntArt,apple-shooter,apple-worm
asteroids,BadPiggies,Balatro,BaldisBasics,BallBlast,Basket Random,BasketBallFrvr,basketball-legends,basketball-superstars,BasketBattle,battleship,BeatBlock
BindingOfIsaac,BitLife,BitPlanes,Black Jack,BlockBlast,BlockBlast2,Bloxorz,boba-simulator,BobTheRobber,BottleJump3D,BowMasters,Boxing Random
breakout,brotato,BSR,BTD1,BTD2,BTD3,BTD4,BTD5,calculator,CandyCrush,CapyClicker,checkers
chess,COD4,CODBlackOps,CODdefiance,CODMW,CODWAW,ColorMatch,color-switch,ColorWaterSort,connect-four,cookie-clicker,CookingMama
CookingMama2,CookingMama3,CoreBall,CountMasters,cover-orange,cover-orange-2,crazy-penguin-catapult,CrossyRoad,CutTheRope,Dalgona,DigDeep,DigOutofPrison
dino-run,DogeMiner,DogeMiner2,DoodleJump,DOOM,dots-and-boxes,DrawRunner,DriftBoss,Duck Life 1,Duck Life 2,Duck Life 3,Duck Life 4
Duck Life 5,DumbWaysToDie,eaglercraft,Fallout,FeedAndGrowFish,Fih,FindTheAlien,FireBoyAndWaterGirl2,FireBoyAndWaterGirl3,FireBoyWaterGirl,Five Nights at Epstein's,FlappyBird
FlappyDunk,FNAF 1,FNAF 2,FNAF 3,FNAF 4,FNAF Sister Location,FNAFUCN,ForknSausage,FridayNightFunkin,frogger,FruitNinja,geometry-dash
getaway-shootout-2,GettingOverIt,going-balls,GoogleBaseBall,google-dino,GoogleFeud,Granny,Granny2,Granny3,GrindCraft,GrowYourGarden,GTA2
GTA3,GTAChina,GunSpin,hangman,helicopter,HollowKnight,HouseOfHazards,IdleMiningEmpire,iframe-tester,ImpossibleQuiz,IronLung,IronSnout
JohnnyTrigger,JourneyDownhill,just-a-platformer,just-hit-the-button,KickTheBuddy,Kindergarten,Kindergarten2,Kindergarten3,leaf-blower-revolution,learn-how-to-fly-3,learn-to-fly-idle,LevelDevil
lights-out,little-alchemy-2,mastermind,math-sprint,memory-match,MetalGearSolid,minecraft-tower-defense,minesweeper,MobControl,moto-x3m,MotoX3m2,MotoX3m3
MrMine,nonogram,noob-miner,NubbysNumberFactory,obby-rainbow-tower,pi,piano-tiles,PizzeriaSim,Plinko,PokemonEmerald,pong,pou
press-the-button,PVZ,PVZ2,raffle,random-number-generator,reaction-time-test,RedBall4,RetroBowl,reversi,riddle-school,rocket-league,RoofTopSnipers
RoofTopSnipers2,Run1,Run2,Run3,sans-fight,sausage-flip,SilkSong,simon-says,SliceItAll,slice-master,slime-rancher,slope
snake,snowball,Soccer Random,solitaire,sonic-the-hedgehog,sonic-the-hedgehog-2,sonic-the-hedgehog-3,SpaceBarClicker,space-invaders,space-waves,stacktris,StarDewValley
State.io,StickmanAndGuns,stickman-hook,StrangeRopePolice,StreetFighter2,StreetRacer,SubwaySurfers,SuikaGame,super-mario-64,SuperMarioSunshine,supit-dept,Tag
Terraria,Tetris,tic-tac-toe,TimeShooter2,TinyFishing,TombOfTheMask,troll-face-quest-1,troll-face-quest-2,troll-face-quest-3,troll-face-quest-4,troll-face-quest-5,troll-face-quest-6
troll-face-quest-7,TwerkRace3D,typing-speed-test,UltraKill,Uno,vex-1,vex-2,vex-3,vex-4,vex-5,vex-6,vex-7
Volley Random,volleyball-challenge,WebFishing,whack-a-mole,whack-your-boss,Wheely,Wheely2,Wheely3,Wheely4,Wheely5,Wheely6,Wheely7
Wheely8,word-counter,Wordle,WorldsHardestGame,YouVS100Skibidi
$games$, E'\\r?\\n', ',', 'g'), ',') AS listed(game_id)
WHERE btrim(game_id) <> ''
ON CONFLICT (game_id) DO NOTHING;

INSERT INTO public.quest_templates (period, title, description, metric, target, reward)
VALUES
    ('daily', 'Warm Up', 'Play any game for 15 minutes.', 'play_minutes', 15, 5),
    ('daily', 'Game Time', 'Play any game for 30 minutes.', 'play_minutes', 30, 5),
    ('daily', 'Daily Marathon', 'Play any game for 45 minutes.', 'play_minutes', 45, 5),
    ('daily', 'Show Some Love', 'Like 3 different games.', 'like_games', 3, 5),
    ('daily', 'Fan Favorite', 'Like 5 different games.', 'like_games', 5, 5),
    ('weekly', 'Weekly Player', 'Play any game for 90 minutes this week.', 'play_minutes', 90, 25),
    ('weekly', 'Weekend Warrior', 'Play any game for 180 minutes this week.', 'play_minutes', 180, 25),
    ('weekly', 'Game Explorer', 'Like 10 different games this week.', 'like_games', 10, 25),
    ('weekly', 'Dedicated Gamer', 'Play any game for 300 minutes this week.', 'play_minutes', 300, 25),
    ('weekly', 'Big Fan', 'Like 15 different games this week.', 'like_games', 15, 25),
    ('monthly', 'Monthly Player', 'Play any game for 300 minutes this month.', 'play_minutes', 300, 100),
    ('monthly', 'Deep Dive', 'Play any game for 600 minutes this month.', 'play_minutes', 600, 100),
    ('monthly', 'Game Collector', 'Like 25 different games this month.', 'like_games', 25, 100),
    ('monthly', 'All In', 'Play any game for 1,000 minutes this month.', 'play_minutes', 1000, 100),
    ('monthly', 'Super Fan', 'Like 40 different games this month.', 'like_games', 40, 100);

CREATE OR REPLACE FUNCTION public.quest_period_start(
    p_period text,
    p_at timestamptz DEFAULT statement_timestamp()
)
RETURNS date
LANGUAGE sql
IMMUTABLE
SET search_path = pg_catalog
AS $$
    SELECT CASE p_period
        WHEN 'daily' THEN (p_at AT TIME ZONE 'UTC')::date
        WHEN 'weekly' THEN date_trunc('week', p_at AT TIME ZONE 'UTC')::date
        WHEN 'monthly' THEN date_trunc('month', p_at AT TIME ZONE 'UTC')::date
        ELSE NULL
    END;
$$;

CREATE OR REPLACE FUNCTION public.assign_random_quests(
    p_user_id uuid,
    p_period text
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
    current_period_start date;
    assigned_count integer;
BEGIN
    IF p_period IS NULL OR p_period NOT IN ('daily', 'weekly', 'monthly') THEN
        RAISE EXCEPTION 'Invalid quest period'
            USING ERRCODE = '22023';
    END IF;

    PERFORM 1
    FROM auth.users AS account
    WHERE account.id = p_user_id
    FOR UPDATE;
    current_period_start := public.quest_period_start(p_period);

    DELETE FROM public.user_quests
    WHERE user_id = p_user_id
      AND period_start = current_period_start
      AND completed_at IS NULL;

    WITH eligible AS (
        SELECT template.id
        FROM public.quest_templates AS template
        WHERE template.period = p_period
          AND template.active
          AND NOT EXISTS (
              SELECT 1
              FROM public.user_quests AS existing
              WHERE existing.user_id = p_user_id
                AND existing.template_id = template.id
                AND existing.period_start = current_period_start
          )
        ORDER BY random()
        LIMIT 3
    )
    INSERT INTO public.user_quests (
        user_id, template_id, quest_period, quest_title, quest_description,
        quest_metric, quest_target, quest_reward, period_start
    )
    SELECT p_user_id, template.id, template.period, template.title,
           template.description, template.metric, template.target,
           template.reward, current_period_start
    FROM eligible
    JOIN public.quest_templates AS template ON template.id = eligible.id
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
    claimed_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
    caller_id uuid := auth.uid();
    period_name text;
    setting_enabled boolean;
BEGIN
    IF caller_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required'
            USING ERRCODE = '42501';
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
            WHEN assigned.quest_metric = 'play_minutes'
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
        assigned.claimed_at
    FROM public.user_quests AS assigned
    WHERE assigned.user_id = caller_id
      AND assigned.period_start = public.quest_period_start(assigned.quest_period)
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
BEGIN
    IF caller_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required'
            USING ERRCODE = '42501';
    END IF;

    IF p_game_id IS NULL OR char_length(btrim(p_game_id)) NOT BETWEEN 1 AND 100 THEN
        RAISE EXCEPTION 'A valid game ID is required'
            USING ERRCODE = '22023';
    END IF;
    IF NOT EXISTS (
        SELECT 1
        FROM public.quest_valid_games AS valid_game
        WHERE valid_game.game_id = lower(btrim(p_game_id))
    ) THEN
        RAISE EXCEPTION 'This game is not in the quest game catalog'
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.user_quest_playtime_state (user_id, last_heartbeat_at, last_game_id)
    VALUES (caller_id, heartbeat_now, btrim(p_game_id))
    ON CONFLICT (user_id) DO NOTHING;

    SELECT state.last_heartbeat_at, state.last_game_id
    INTO previous_heartbeat, previous_game_id
    FROM public.user_quest_playtime_state AS state
    WHERE state.user_id = caller_id
    FOR UPDATE;

    heartbeat_now := clock_timestamp();

    UPDATE public.user_quest_playtime_state
    SET last_heartbeat_at = heartbeat_now,
        last_game_id = btrim(p_game_id)
    WHERE user_id = caller_id;

    elapsed_seconds := floor(
        extract(epoch FROM heartbeat_now - previous_heartbeat)
    )::integer;

    IF elapsed_seconds < 10 OR elapsed_seconds > 30
       OR previous_game_id <> btrim(p_game_id) THEN
        RETURN;
    END IF;

    elapsed_seconds := LEAST(elapsed_seconds, 20);

    UPDATE public.user_quests AS assigned
    SET progress = LEAST(assigned.quest_target * 60, assigned.progress + elapsed_seconds),
        completed_at = CASE
            WHEN assigned.progress + elapsed_seconds >= assigned.quest_target * 60
                THEN COALESCE(assigned.completed_at, heartbeat_now)
            ELSE assigned.completed_at
        END
    WHERE assigned.user_id = caller_id
      AND assigned.quest_metric = 'play_minutes'
      AND assigned.period_start = public.quest_period_start(assigned.quest_period, heartbeat_now)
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
              AND assigned.claimed_at IS NULL
              AND assigned.progress < assigned.quest_target;
        END IF;
    END LOOP;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS quest_like_progress_after_insert ON public.likes;
CREATE TRIGGER quest_like_progress_after_insert
AFTER INSERT ON public.likes
FOR EACH ROW
EXECUTE FUNCTION public.record_quest_like_progress();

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
      AND assigned.progress >= CASE
          WHEN assigned.quest_metric = 'play_minutes' THEN assigned.quest_target * 60
          ELSE assigned.quest_target
      END
    RETURNING assigned.quest_reward INTO reward_amount;

    IF reward_amount IS NULL THEN
        RAISE EXCEPTION 'Quest is not complete, is expired, or was already claimed'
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
    id uuid, period text, title text, description text, metric text,
    target integer, reward integer, active boolean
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
           template.metric, template.target, template.reward, template.active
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
    p_active boolean
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
    saved_id uuid;
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    IF p_period IS NULL OR p_period NOT IN ('daily', 'weekly', 'monthly')
       OR p_metric NOT IN ('play_minutes', 'like_games')
       OR p_target IS NULL OR p_target NOT BETWEEN 1 AND 10000
       OR p_reward IS NULL
       OR (p_period = 'daily' AND p_reward NOT BETWEEN 1 AND 5)
       OR (p_period = 'weekly' AND p_reward NOT BETWEEN 1 AND 25)
       OR (p_period = 'monthly' AND p_reward NOT BETWEEN 1 AND 100)
       OR p_title IS NULL OR char_length(btrim(p_title)) NOT BETWEEN 1 AND 80
       OR p_description IS NULL OR char_length(btrim(p_description)) NOT BETWEEN 1 AND 240
       OR p_active IS NULL THEN
        RAISE EXCEPTION 'Quest values are invalid or exceed the period reward limit'
            USING ERRCODE = '22023';
    END IF;

    IF p_template_id IS NULL THEN
        INSERT INTO public.quest_templates (
            period, title, description, metric, target, reward, active
        )
        VALUES (
            p_period, btrim(p_title), btrim(p_description), p_metric,
            p_target, p_reward, p_active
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

CREATE OR REPLACE FUNCTION public.admin_delete_quest_template(p_template_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT COALESCE(public.is_admin(), false) THEN
        RAISE EXCEPTION 'Owner access required' USING ERRCODE = '42501';
    END IF;
    DELETE FROM public.quest_templates WHERE id = p_template_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Quest template not found' USING ERRCODE = '22023';
    END IF;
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

CREATE OR REPLACE FUNCTION public.admin_list_quest_assignments(p_user_id uuid DEFAULT NULL)
RETURNS TABLE (
    id uuid, user_id uuid, username text, period text, title text,
    description text, metric text, target integer, progress integer,
    reward integer, period_start date, completed_at timestamptz,
    claimed_at timestamptz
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
               WHEN assigned.quest_metric = 'play_minutes'
                   THEN floor(assigned.progress / 60.0)::integer
               ELSE assigned.progress
           END,
           assigned.quest_reward,
           assigned.period_start, assigned.completed_at, assigned.claimed_at
    FROM public.user_quests AS assigned
    JOIN auth.users AS account ON account.id = assigned.user_id
    WHERE p_user_id IS NULL OR assigned.user_id = p_user_id
    ORDER BY assigned.period_start DESC, assigned.assigned_at DESC
    LIMIT 1000;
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
    DELETE FROM public.user_quests
    WHERE id = p_quest_id AND claimed_at IS NULL;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Quest not found or reward already claimed'
            USING ERRCODE = '22023';
    END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.quest_period_start(text, timestamptz)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.assign_random_quests(uuid, text)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.record_quest_like_progress()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_my_quests()
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.track_quest_playtime(text)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.claim_quest_reward(uuid)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_list_quest_templates()
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_save_quest_template(uuid, text, text, text, text, integer, integer, boolean)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_delete_quest_template(uuid)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_set_quest_auto_assignment(boolean)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_get_quest_auto_assignment()
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_assign_random_quests(uuid, text)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_list_quest_assignments(uuid)
    FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_delete_quest_assignment(uuid)
    FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.get_my_quests() TO authenticated;
GRANT EXECUTE ON FUNCTION public.track_quest_playtime(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.claim_quest_reward(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_quest_templates() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_save_quest_template(uuid, text, text, text, text, integer, integer, boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_delete_quest_template(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_quest_auto_assignment(boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_quest_auto_assignment() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_assign_random_quests(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_quest_assignments(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_delete_quest_assignment(uuid) TO authenticated;

COMMIT;
