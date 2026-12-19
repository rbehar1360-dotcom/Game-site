-- Register the five new games in the backend catalog.
-- Existing rows with matching IDs are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES
    ('DigOutofPrison', 'Dig Out of Prison', 'games/DigOutofPrison.html', 'Game Images/DigOutOfPrison.jpg'),
    ('Granny2', 'Granny 2', 'games/Granny2.html', 'Game Images/Granny2.jpg'),
    ('Granny3', 'Granny 3', 'games/Granny3.html', 'Game Images/Granny3.jpg'),
    ('Granny', 'Granny', 'games/Granny.html', 'Game Images/Granny.png'),
    ('GrowYourGarden', 'Grow Your Garden', 'games/GrowYourGarden.html', 'Game Images/GrowYourGarden.jpg')
ON CONFLICT (id) DO NOTHING;
