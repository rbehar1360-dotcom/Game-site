-- Register the 25 newly added games in the backend catalog.
-- Existing rows with matching IDs are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES
    ('BazookaBoy', 'Bazooka Boy', 'games/BazookaBoy.html', 'Game Images/BazookaBoy.jpg'),
    ('BridgeRace', 'Bridge Race', 'games/BridgeRace.html', 'Game Images/BridgeRace.avif'),
    ('CannonBalls3D', 'Cannon Balls 3D', 'games/CannonBalls3D.html', 'Game Images/CannonBalls3D.jpg'),
    ('BasketBattle', 'Basket Battle', 'games/BasketBattle.html', 'Game Images/BasketBattle.jpg'),
    ('COD4', 'Call of Duty 4: Modern Warfare', 'games/COD4.html', 'Game Images/COD4.jpg'),
    ('CODBlackOps', 'Call of Duty: Black Ops', 'games/CODBlackOps.html', 'Game Images/CODBlackOps.jpg'),
    ('CODdefiance', 'Call of Duty: Defiance', 'games/CODdefiance.html', 'Game Images/CODDefiance.jpg'),
    ('CODMW', 'Call of Duty: Modern Warfare Mobilized', 'games/CODMW.html', 'Game Images/COD4Mobilized.jpg'),
    ('CODWAW', 'Call of Duty: World at War', 'games/CODWAW.html', 'Game Images/CODWAW.jpg'),
    ('Fallout', 'Fallout', 'games/Fallout.html', 'Game Images/Fallout.jpg'),
    ('FNAFUCN', 'Five Nights at Freddy''s: Ultimate Custom Night', 'games/FNAFUCN.html', 'Game Images/FNAFUCN.jpg'),
    ('GTA2', 'GTA 2', 'games/GTA2.html', 'Game Images/GTA2.jpg'),
    ('GTA3', 'GTA 3', 'games/GTA3.html', 'Game Images/GTA3.jpg'),
    ('GTAChina', 'GTA China', 'games/GTAChina.html', 'Game Images/GTAChina.jpg'),
    ('GunSpin', 'Gun Spin', 'games/GunSpin.html', 'Game Images/GunSpin.png'),
    ('IronSnout', 'Iron Snout', 'games/IronSnout.html', 'Game Images/IronSnout.png'),
    ('MetalGearSolid', 'Metal Gear Solid', 'games/MetalGearSolid.html', 'Game Images/MetalGearSolid.jpg'),
    ('SuperMarioSunshine', 'Super Mario Sunshine', 'games/SuperMarioSunshine.html', 'Game Images/SuperMarioSunshine.jpg'),
    ('MagicTiles3', 'Magic Tiles 3', 'games/MagicTiles3.html', 'Game Images/MagicTiles3.png'),
    ('MinecraftStoryMode', 'Minecraft Story Mode', 'games/MinecraftStoryMode.html', 'Game Images/MinecraftStoryMode.jpg'),
    ('SliceItAll', 'Slice It All', 'games/SliceItAll.html', 'Game Images/SliceItAll.jpg'),
    ('StickmanAndGuns', 'Stickman and Guns', 'games/StickmanAndGuns.html', 'Game Images/StickmanAndGuns.avif'),
    ('TinyFishing', 'Tiny Fishing', 'games/TinyFishing.html', 'Game Images/TinyFishing.jpg'),
    ('TombOfTheMask', 'Tomb of the Mask', 'games/TombOfTheMask.html', 'Game Images/TombOfTheMask.png'),
    ('Uno', 'Uno', 'games/Uno.html', 'Game Images/Uno.png')
ON CONFLICT (id) DO NOTHING;
