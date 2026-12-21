-- Register the 25 newly added games in the backend catalog.
-- Existing rows with matching IDs are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES
    ('adofai', 'A Dance of Fire and Ice', 'games/ADOFAI.html', 'Game Images/ADOFAI.jpg'),
    ('pou', 'Pou', 'games/Pou.html', 'Game Images/Pou.png'),
    ('basketball-superstars', 'Basketball Superstars', 'games/BasketBallSuperstars.html', 'Game Images/BasketBallSuperStars.jpg'),
    ('boba-simulator', 'Boba Simulator', 'games/BobaSimulator.html', 'Game Images/BobaSimulator.jpg'),
    ('just-hit-the-button', 'Just Hit the Button', 'games/JustHitTheButton.html', 'Game Images/JustHitTheButton.jpg'),
    ('learn-to-fly-idle', 'Learn to Fly Idle', 'games/LearnToFlyIdle.html', 'Game Images/LearnToFlyIdle.jpg'),
    ('noob-miner', 'Noob Miner', 'games/NoobMiner.html', 'Game Images/NoobMiner.jpg'),
    ('obby-rainbow-tower', 'Obby: Rainbow Tower', 'games/ObbyRainbowTower.html', 'Game Images/ObbyRainbowTower.jpg'),
    ('sausage-flip', 'Sausage Flip', 'games/SausageFlip.html', 'Game Images/SausageFlip.jpg'),
    ('slice-master', 'Slice Master', 'games/SliceMaster.html', 'Game Images/SliceMaster.jpg'),
    ('troll-face-quest-1', 'Troll Face Quest 1', 'games/TrollFaceQuest1.html', 'Game Images/TrollFaceQuest.jpg'),
    ('troll-face-quest-2', 'Troll Face Quest 2', 'games/TrollFaceQuest2.html', 'Game Images/TrollFaceQuest2.jpg'),
    ('troll-face-quest-3', 'Troll Face Quest 3', 'games/TrollFaceQuest3.html', 'Game Images/TrollFaceQuest3.jpg'),
    ('troll-face-quest-4', 'Troll Face Quest 4', 'games/TrollFaceQuest4.html', 'Game Images/TrollFaceQuest4.jpg'),
    ('troll-face-quest-5', 'Troll Face Quest 5', 'games/TrollFaceQuest5.html', 'Game Images/TrollFaceQuest5.jpg'),
    ('troll-face-quest-6', 'Troll Face Quest 6', 'games/TrollFaceQuest6.html', 'Game Images/TrollFaceQuest6.webp'),
    ('troll-face-quest-7', 'Troll Face Quest 7', 'games/TrollFaceQuest7.html', 'Game Images/TrollFaceQuest7.jpg'),
    ('vex-1', 'Vex 1', 'games/Vex1.html', 'Game Images/vex1.jpg'),
    ('vex-2', 'Vex 2', 'games/Vex2.html', 'Game Images/vex2.jpg'),
    ('vex-3', 'Vex 3', 'games/Vex3.html', 'Game Images/vex3.jpg'),
    ('vex-4', 'Vex 4', 'games/Vex4.html', 'Game Images/vex4.jpeg'),
    ('vex-5', 'Vex 5', 'games/Vex5.html', 'Game Images/vex5.jpg'),
    ('vex-6', 'Vex 6', 'games/Vex6.html', 'Game Images/vex6.jpg'),
    ('vex-7', 'Vex 7', 'games/Vex7.html', 'Game Images/vex7.jpg'),
    ('vex-8', 'Vex 8', 'games/Vex8.html', 'Game Images/vex8.jpg')
ON CONFLICT (id) DO NOTHING;
