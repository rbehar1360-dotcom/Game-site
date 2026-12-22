-- Register Breakout in the backend catalog.
-- Existing rows with the same ID are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES (
    'breakout',
    'Breakout',
    'games/Breakout.html',
    'Game Images/Breakout.svg'
)
ON CONFLICT (id) DO NOTHING;
