-- Remove abandoned games from the backend catalog.
DELETE FROM public.games
WHERE id IN (
    'BazookaBoy',
    'BridgeRace',
    'CannonBalls3D',
    'MagicTiles3',
    'MinecraftStoryMode'
);
