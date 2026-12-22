-- Register the 24 newly added games in the backend catalog.
-- Existing rows with matching IDs are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES
    ('minecraft-tower-defense', 'Minecraft Tower Defense', 'games/MinecraftTowerDefense.html', 'Game Images/MinecraftTowerDefense.svg'),
    ('apple-shooter', 'Apple Shooter', 'games/AppleShooter.html', 'Game Images/AppleShooter.svg'),
    ('apple-worm', 'Apple Worm', 'games/AppleWorm.html', 'Game Images/AppleWorm.svg'),
    ('brotato', 'Brotato', 'games/Brotato.html', 'Game Images/Brotato.svg'),
    ('cover-orange', 'Cover Orange', 'games/CoverOrange.html', 'Game Images/CoverOrange.svg'),
    ('cover-orange-2', 'Cover Orange 2', 'games/CoverOrange2.html', 'Game Images/CoverOrange2.svg'),
    ('crazy-penguin-catapult', 'Crazy Penguin Catapult', 'games/CrazyPenguinCatapult.html', 'Game Images/CrazyPenguinCatapult.svg'),
    ('dino-run', 'Dino Run', 'games/DinoRun.html', 'Game Images/DinoRun.svg'),
    ('getaway-shootout-2', 'Getaway Shootout 2', 'games/GetawayShootout2.html', 'Game Images/GetawayShootout2.svg'),
    ('going-balls', 'Going Balls', 'games/GoingBalls.html', 'Game Images/GoingBalls.svg'),
    ('google-dino', 'Google Dino', 'games/GoogleDino.html', 'Game Images/GoogleDino.svg'),
    ('just-a-platformer', 'Just a Platformer', 'games/JustAPlatformer.html', 'Game Images/JustAPlatformer.svg'),
    ('leaf-blower-revolution', 'Leaf Blower Revolution', 'games/LeafBlowerRevolution.html', 'Game Images/LeafBlowerRevolution.svg'),
    ('little-alchemy-2', 'Little Alchemy 2', 'games/LittleAlchemy2.html', 'Game Images/LittleAlchemy2.svg'),
    ('riddle-school', 'Riddle School', 'games/RiddleSchool.html', 'Game Images/RiddleSchool.svg'),
    ('rocket-league', 'Rocket League', 'games/RocketLeague.html', 'Game Images/RocketLeague.svg'),
    ('solitaire', 'Solitaire', 'games/Solitaire.html', 'Game Images/Solitaire.svg'),
    ('sonic-the-hedgehog', 'Sonic the Hedgehog', 'games/SonicTheHedgehog.html', 'Game Images/SonicTheHedgehog.svg'),
    ('sonic-the-hedgehog-2', 'Sonic the Hedgehog 2', 'games/SonicTheHedgehog2.html', 'Game Images/SonicTheHedgehog2.svg'),
    ('sonic-the-hedgehog-3', 'Sonic the Hedgehog 3', 'games/SonicTheHedgehog3.html', 'Game Images/SonicTheHedgehog3.svg'),
    ('stacktris', 'Stacktris', 'games/Stacktris.html', 'Game Images/Stacktris.svg'),
    ('supit-dept', 'Supit Dept', 'games/SupitDept.html', 'Game Images/SupitDept.svg'),
    ('volleyball-challenge', 'Volleyball Challenge', 'games/VolleyballChallenge.html', 'Game Images/VolleyballChallenge.svg'),
    ('whack-your-boss', 'Whack Your Boss', 'games/WhackYourBoss.html', 'Game Images/WhackYourBoss.svg')
ON CONFLICT (id) DO NOTHING;
