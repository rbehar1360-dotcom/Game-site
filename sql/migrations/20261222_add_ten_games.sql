-- Register the ten new games in the backend catalog.
-- Existing rows with matching IDs are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES
    ('15-puzzle', '15 Puzzle', 'games/Puzzle15.html', 'Game Images/Puzzle15.svg'),
    ('asteroids', 'Asteroids', 'games/Asteroids.html', 'Game Images/Asteroids.svg'),
    ('frogger', 'Frogger', 'games/Frogger.html', 'Game Images/Frogger.svg'),
    ('helicopter', 'Helicopter', 'games/Helicopter.html', 'Game Images/Helicopter.svg'),
    ('lights-out', 'Lights Out', 'games/LightsOut.html', 'Game Images/LightsOut.svg'),
    ('mastermind', 'Mastermind', 'games/Mastermind.html', 'Game Images/Mastermind.svg'),
    ('nonogram', 'Nonogram', 'games/Nonogram.html', 'Game Images/Nonogram.svg'),
    ('piano-tiles', 'Piano Tiles', 'games/PianoTiles.html', 'Game Images/PianoTiles.svg'),
    ('pong', 'Pong', 'games/Pong.html', 'Game Images/Pong.svg'),
    ('space-invaders', 'Space Invaders', 'games/SpaceInvaders.html', 'Game Images/SpaceInvaders.svg')
ON CONFLICT (id) DO NOTHING;
