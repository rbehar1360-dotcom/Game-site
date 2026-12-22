-- Register Minesweeper in the backend catalog.
-- Existing rows with the same ID are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES (
    'minesweeper',
    'Minesweeper',
    'games/Minesweeper.html',
    'Game Images/Minesweeper.svg'
)
ON CONFLICT (id) DO NOTHING;
