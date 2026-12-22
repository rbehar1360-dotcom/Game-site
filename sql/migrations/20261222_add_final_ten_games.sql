-- Register the final ten mini-games in the backend catalog.
-- Existing rows with matching IDs are left unchanged.
INSERT INTO public.games (id, name, url, image)
VALUES
    ('tic-tac-toe', 'Tic Tac Toe', 'games/TicTacToe.html', 'Game Images/TicTacToe.svg'),
    ('checkers', 'Checkers', 'games/Checkers.html', 'Game Images/Checkers.svg'),
    ('battleship', 'Battleship', 'games/Battleship.html', 'Game Images/Battleship.svg'),
    ('reversi', 'Reversi', 'games/Reversi.html', 'Game Images/Reversi.svg'),
    ('dots-and-boxes', 'Dots and Boxes', 'games/DotsAndBoxes.html', 'Game Images/DotsAndBoxes.svg'),
    ('typing-speed-test', 'Typing Speed Test', 'games/TypingSpeedTest.html', 'Game Images/TypingSpeedTest.svg'),
    ('color-switch', 'Color Switch', 'games/ColorSwitch.html', 'Game Images/ColorSwitch.svg'),
    ('hangman', 'Hangman', 'games/Hangman.html', 'Game Images/Hangman.svg'),
    ('memory-match', 'Memory Match', 'games/MemoryMatch.html', 'Game Images/MemoryMatch.svg'),
    ('math-sprint', 'Math Sprint', 'games/MathSprint.html', 'Game Images/MathSprint.svg')
ON CONFLICT (id) DO NOTHING;
