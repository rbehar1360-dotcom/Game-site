-- Register the four new mini-games in the backend catalog.
-- Existing rows with matching IDs are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES
    ('connect-four', 'Connect Four', 'games/ConnectFour.html', 'Game Images/ConnectFour.svg'),
    ('reaction-time-test', 'Reaction Time Test', 'games/ReactionTimeTest.html', 'Game Images/ReactionTimeTest.svg'),
    ('simon-says', 'Simon Says', 'games/SimonSays.html', 'Game Images/SimonSays.svg'),
    ('whack-a-mole', 'Whack-a-Mole', 'games/WhackAMole.html', 'Game Images/WhackAMole.svg')
ON CONFLICT (id) DO NOTHING;
