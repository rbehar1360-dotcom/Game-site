-- Register Random Number Generator in the backend catalog.
-- Existing rows with the same ID are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES (
    'random-number-generator',
    'Random Number Generator',
    'games/RandomNumberGenerator.html',
    'Game Images/RandomNumberGenerator.svg'
)
ON CONFLICT (id) DO NOTHING;
