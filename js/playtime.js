// =========================================
// GAME PLAYTIME TRACKER (FIXED)
// =========================================

(function () {

    // =========================================
    // GAME ID
    // =========================================

    function getGameId() {
        const pathSegment = window.location.pathname
            .split("/")
            .filter(Boolean)
            .pop() || "";
        const filename = decodeURIComponent(pathSegment)
            .replace(/\.html$/i, "")
            .toLowerCase();

        const gameMap = {
  "pi.html": "pi",
  "snake.html": "snake",
  "Iframetester.html": "iframe-tester",
  "calc.html": "calculator",
  "GeometryDash.html": "geometry-dash",
  "BasketBallLegends2020.html": "basketball-legends",
  "cookieclicker.html": "cookie-clicker",
  "EaglerCraft.html": "eaglercraft",
  "Chess.html": "chess",
  "Snowball.html": "snowball",
  "SpaceWaves.html": "space-waves",
  "Raffle.html": "raffle",
  "PressTheButton.html": "press-the-button",
  "SlimeRancher.html": "slime-rancher",
  "GrindCraft.html": "GrindCraft",
  "Stickmanhook.html": "stickman-hook",
  "Slope.html": "slope",
  "Wordcounter.html": "word-counter",
  "Motom.html": "moto-x3m",
  "SuperMario.html": "super-mario-64",
  "LearnHowToFly3.html": "learn-how-to-fly-3",
  "PVZ.html": "PVZ",
  "SubwaySurfers.html": "SubwaySurfers",
  "DriftBoss.html": "DriftBoss",
  "SansFight.html": "sans-fight",
  "CountMasters.html": "CountMasters",
  "FireBoyandWaterGirl.html": "FireBoyWaterGirl",
  "StreetRacer.html": "StreetRacer",
  "FridayNightFunkin.html": "FridayNightFunkin",
  "AntArt.html": "AntArt",
  "SilkSong.html": "SilkSong",
  "KickTheBuddy.html": "KickTheBuddy",
  "PVZ2.html": "PVZ2",
  "IdleMiningEmpire.html": "IdleMiningEmpire",
  "StarDewValley.html": "StarDewValley",
  "StrangeRopePolice.html": "StrangeRopePolice",
  "TimeShooter2.html": "TimeShooter2",
  "DuckLife1.html": "Duck Life 1",
  "DuckLife2.html": "Duck Life 2",
  "DuckLife3.html": "Duck Life 3",
  "DuckLife4.html": "Duck Life 4",
  "DuckLife5.html": "Duck Life 5",
  "FNAF1.html": "FNAF 1",
  "FNAF2.html": "FNAF 2",
  "FNAF3.html": "FNAF 3",
  "FNAF4.html": "FNAF 4",
  "FNAFSisterLocation.html": "FNAF Sister Location",
  "Tag.html": "Tag",
  "FiveNightsAtEpsteins.html": "Five Nights at Epstein's",
  "Balatro.html": "Balatro",
  "BasketRandom.html": "Basket Random",
  "SoccerRandom.html": "Soccer Random",
  "VolleyRandom.html": "Volley Random",
  "BoxingRandom.html": "Boxing Random",
  "BasketBallFrvr.html": "BasketBallFrvr",
  "BlackJack.html": "Black Jack",
  "BitPlanes.html": "BitPlanes",
  "BobTheRobber.html": "BobTheRobber",
  "DogeMiner.html": "DogeMiner",
  "DogeMiner2.html": "DogeMiner2",
  "FruitNinja.html": "FruitNinja",
  "JohnnyTrigger.html": "JohnnyTrigger",
  "MotoX3m2.html": "MotoX3m2",
  "MotoX3m3.html": "MotoX3m3",
  "MrMine.html": "MrMine",
  "RoofTopSnipers.html": "RoofTopSnipers",
  "RoofTopSnipers2.html": "RoofTopSnipers2",
  "Run3.html": "Run3",
  "Wheely.html": "Wheely",
  "Wheely2.html": "Wheely2",
  "Wheely3.html": "Wheely3",
  "Wheely4.html": "Wheely4",
  "Wheely5.html": "Wheely5",
  "Wheely6.html": "Wheely6",
  "Wheely7.html": "Wheely7",
  "Wheely8.html": "Wheely8",
  "WorldsHardestGame.html": "WorldsHardestGame",
  "YouVS100Skibidi.html": "YouVS100Skibidi",
  "clangrybirds.html": "AngryBirds",
  "clangrybirds2.html": "AngryBirds2",
  "clbindingofisaccsheeptime.html": "BindingOfIsaac",
  "clbitlife.html": "BitLife",
  "clblockblast.html": "BlockBlast",
  "clblockblastv2.html": "BlockBlast2",
  "clbloonsTD1.html": "BTD1",
  "clbloonsTD2.html": "BTD2",
  "clbloonsTD3.html": "BTD3",
  "clbloonsTD4.html": "BTD4",
  "clbtd5.html": "BTD5",
  "clcapybaraclicker.html": "CapyClicker",
  "clcoreball.html": "CoreBall",
  "climpossiblequiz.html": "ImpossibleQuiz",
  "clrun-2.html": "Run2",
  "clrun.html": "Run1",
  "clStreetFighter2Arcade.html": "StreetFighter2",
  "doodle-jump.html": "DoodleJump",
  "plinko.html": "Plinko",
  "pokemon-emerald.html": "PokemonEmerald",
  "google-feud.html": "GoogleFeud",
  "wordle.html": "Wordle",
  "60Seconds.html": "60Seconds",
  "2048.html": "2048",
  "AdventureCapitalist.html": "AdventureCapitalist",
  "BadPiggies.html": "BadPiggies",
  "BaldisBasics.html": "BaldisBasics",
  "Bloxorz.html": "Bloxorz",
  "BSR.html": "BSR",
  "CandyCrush.html": "CandyCrush",
  "CutTheRope.html": "CutTheRope",
  "Dalgona.html": "Dalgona",
  "DrawRunner.html": "DrawRunner",
  "DumbWaysToDie.html": "DumbWaysToDie",
  "FlappyBird.html": "FlappyBird",
  "GettingOverIt.html": "GettingOverIt",
  "GoogleBaseBall.html": "GoogleBaseBall",
  "HollowKnight.html": "HollowKnight",
  "Kindergarten.html": "Kindergarten",
  "Kindergarten2.html": "Kindergarten2",
  "Kindergarten3.html": "Kindergarten3",
  "PizzeriaSim.html": "PizzeriaSim",
  "RedBall4.html": "RedBall4",
  "Terraria.html": "Terraria",
  "ADifficultGameAboutClimbing.html": "ADifficultGameAboutClimbing",
  "AnimalCrossing.html": "AnimalCrossing",
  "BallBlast.html": "BallBlast",
  "BeatBlock.html": "BeatBlock",
  "BottleJump3D.html": "BottleJump3D",
  "BowMasters.html": "BowMasters",
  "LevelDevil.html": "LevelDevil",
  "NubbysNumberFactory.html": "NubbysNumberFactory",
  "RetroBowl.html": "RetroBowl",
  "ColorMatch.html": "ColorMatch",
  "ColorWaterSort.html": "ColorWaterSort",
  "CookingMama.html": "CookingMama",
  "CookingMama2.html": "CookingMama2",
  "CookingMama3.html": "CookingMama3",
  "CrossyRoad.html": "CrossyRoad",
  "DigDeep.html": "DigDeep",
  "DOOM.html": "DOOM",
  "FeedAndGrowFish.html": "FeedAndGrowFish",
  "Fih.html": "Fih",
  "FindTheAlien.html": "FindTheAlien",
  "FireBoyAndWaterGirl2.html": "FireBoyAndWaterGirl2",
  "FireBoyAndWaterGirl3.html": "FireBoyAndWaterGirl3",
  "FlappyDunk.html": "FlappyDunk",
  "ForknSausage.html": "ForknSausage",
  "UltraKill.html": "UltraKill",
  "HouseOfHazards.html": "HouseOfHazards",
  "IronLung.html": "IronLung",
  "JourneyDownhill.html": "JourneyDownhill",
  "MobControl.html": "MobControl",
  "SpaceBarClicker.html": "SpaceBarClicker",
  "State.io.html": "State.io",
  "SuikaGame.html": "SuikaGame",
  "Tetris.html": "Tetris",
  "TwerkRace3D.html": "TwerkRace3D",
  "WebFishing.html": "WebFishing",
  "BasketBattle.html": "BasketBattle",
  "COD4.html": "COD4",
  "CODBlackOps.html": "CODBlackOps",
  "CODdefiance.html": "CODdefiance",
  "CODMW.html": "CODMW",
  "CODWAW.html": "CODWAW",
  "Fallout.html": "Fallout",
  "FNAFUCN.html": "FNAFUCN",
  "GTA2.html": "GTA2",
  "GTA3.html": "GTA3",
  "GTAChina.html": "GTAChina",
  "GunSpin.html": "GunSpin",
  "IronSnout.html": "IronSnout",
  "MetalGearSolid.html": "MetalGearSolid",
  "SuperMarioSunshine.html": "SuperMarioSunshine",
  "SliceItAll.html": "SliceItAll",
  "StickmanAndGuns.html": "StickmanAndGuns",
  "TinyFishing.html": "TinyFishing",
  "TombOfTheMask.html": "TombOfTheMask",
  "Uno.html": "Uno",
  "ChessEngine.html": "chess",
  "OldSlimeRancher.html": "slime-rancher",
  "DigOutofPrison.html": "DigOutofPrison",
  "Granny2.html": "Granny2",
  "Granny3.html": "Granny3",
  "Granny.html": "Granny",
  "GrowYourGarden.html": "GrowYourGarden",
  "ADOFAI.html": "adofai",
  "Pou.html": "pou",
  "BasketBallSuperstars.html": "basketball-superstars",
  "BobaSimulator.html": "boba-simulator",
  "JustHitTheButton.html": "just-hit-the-button",
  "LearnToFlyIdle.html": "learn-to-fly-idle",
  "NoobMiner.html": "noob-miner",
  "ObbyRainbowTower.html": "obby-rainbow-tower",
  "SausageFlip.html": "sausage-flip",
  "SliceMaster.html": "slice-master",
  "TrollFaceQuest1.html": "troll-face-quest-1",
  "TrollFaceQuest2.html": "troll-face-quest-2",
  "TrollFaceQuest3.html": "troll-face-quest-3",
  "TrollFaceQuest4.html": "troll-face-quest-4",
  "TrollFaceQuest5.html": "troll-face-quest-5",
  "TrollFaceQuest6.html": "troll-face-quest-6",
  "TrollFaceQuest7.html": "troll-face-quest-7",
  "Vex1.html": "vex-1",
  "Vex2.html": "vex-2",
  "Vex3.html": "vex-3",
  "Vex4.html": "vex-4",
  "Vex5.html": "vex-5",
  "Vex6.html": "vex-6",
  "Vex7.html": "vex-7",
  "Vex8.html": "vex-8",
  "MinecraftTowerDefense.html": "minecraft-tower-defense",
  "AppleShooter.html": "apple-shooter",
  "AppleWorm.html": "apple-worm",
  "Brotato.html": "brotato",
  "CoverOrange.html": "cover-orange",
  "CoverOrange2.html": "cover-orange-2",
  "CrazyPenguinCatapult.html": "crazy-penguin-catapult",
  "DinoRun.html": "dino-run",
  "GetawayShootout2.html": "getaway-shootout-2",
  "GoingBalls.html": "going-balls",
  "GoogleDino.html": "google-dino",
  "JustAPlatformer.html": "just-a-platformer",
  "LeafBlowerRevolution.html": "leaf-blower-revolution",
  "LittleAlchemy2.html": "little-alchemy-2",
  "RiddleSchool.html": "riddle-school",
  "RocketLeague.html": "rocket-league",
  "Solitaire.html": "solitaire",
  "SonicTheHedgehog.html": "sonic-the-hedgehog",
  "SonicTheHedgehog2.html": "sonic-the-hedgehog-2",
  "SonicTheHedgehog3.html": "sonic-the-hedgehog-3",
  "Stacktris.html": "stacktris",
  "SupitDept.html": "supit-dept",
  "VolleyballChallenge.html": "volleyball-challenge",
  "WhackYourBoss.html": "whack-your-boss",
  "Minesweeper.html": "minesweeper",
  "RandomNumberGenerator.html": "random-number-generator",
  "Breakout.html": "breakout",
  "ConnectFour.html": "connect-four",
  "ReactionTimeTest.html": "reaction-time-test",
  "SimonSays.html": "simon-says",
  "WhackAMole.html": "whack-a-mole",
  "Puzzle15.html": "15-puzzle",
  "Asteroids.html": "asteroids",
  "Frogger.html": "frogger",
  "Helicopter.html": "helicopter",
  "LightsOut.html": "lights-out",
  "Mastermind.html": "mastermind",
  "Nonogram.html": "nonogram",
  "PianoTiles.html": "piano-tiles",
  "Pong.html": "pong",
  "SpaceInvaders.html": "space-invaders",
  "TicTacToe.html": "tic-tac-toe",
  "Checkers.html": "checkers",
  "Battleship.html": "battleship",
  "Reversi.html": "reversi",
  "DotsAndBoxes.html": "dots-and-boxes",
  "TypingSpeedTest.html": "typing-speed-test",
  "ColorSwitch.html": "color-switch",
  "Hangman.html": "hangman",
  "MemoryMatch.html": "memory-match",
  "MathSprint.html": "math-sprint"
};

        const mappedFilename = Object.keys(gameMap).find(key =>
            key.replace(/\.html$/i, "").toLowerCase() === filename
        );
        const declaredGameId =
            document.documentElement.dataset.gameId ||
            (document.body && document.body.dataset.gameId);

        return declaredGameId || (mappedFilename && gameMap[mappedFilename]) || null;
    }

    const gameId = getGameId();

    window.gameId = gameId;

    const signupReminderStorageKey = "gamehub-signup-reminder-seconds";
    const signupReminderShownKey = "gamehub-signup-reminder-shown";
    const signupReminderAfterSeconds = 15 * 60; // Restore to 15 * 60 after testing.
    let gameNotificationChannel = null;
    let gameNotificationUserId = null;

    function getNotificationContainer() {
        let container = document.getElementById("gameNotificationContainer");

        if (!container) {
            container = document.createElement("div");
            container.id = "gameNotificationContainer";
            container.className = "game-notification-container";
            document.body.appendChild(container);
        }

        return container;
    }

    function showGameToast(title, message, kind = "info") {
        const toast = document.createElement("div");
        toast.className = `game-notification game-notification-${kind}`;

        const content = document.createElement("div");
        content.className = "game-notification-content";

        const heading = document.createElement("strong");
        heading.textContent = title;
        content.appendChild(heading);

        if (message) {
            const preview = document.createElement("span");
            preview.textContent = message;
            content.appendChild(preview);
        }

        const closeButton = document.createElement("button");
        closeButton.type = "button";
        closeButton.className = "game-notification-close";
        closeButton.setAttribute("aria-label", "Dismiss notification");
        closeButton.textContent = "×";
        closeButton.addEventListener("click", () => toast.remove());

        toast.append(content, closeButton);
        getNotificationContainer().prepend(toast);
        requestAnimationFrame(() => toast.classList.add("show"));

        window.setTimeout(() => {
            toast.classList.remove("show");
            window.setTimeout(() => toast.remove(), 250);
        }, 6000);
    }

    function showSignupReminder() {
        if (document.getElementById("gameSignupReminder")) return;

        const overlay = document.createElement("div");
        overlay.id = "gameSignupReminder";
        overlay.className = "game-signup-reminder-overlay";
        overlay.setAttribute("role", "dialog");
        overlay.setAttribute("aria-modal", "true");
        overlay.setAttribute("aria-labelledby", "gameSignupReminderTitle");

        const dialog = document.createElement("div");
        dialog.className = "game-signup-reminder";

        const heading = document.createElement("h2");
        heading.id = "gameSignupReminderTitle";
        heading.textContent = "Keep your progress";

        const description = document.createElement("p");
        description.textContent = "If you play the site and want to earn rewards and save your progress, sign up for an account.";

        const actions = document.createElement("div");
        actions.className = "game-signup-reminder-actions";

        const dismissButton = document.createElement("button");
        dismissButton.type = "button";
        dismissButton.className = "game-signup-reminder-dismiss";
        dismissButton.textContent = "Not now";
        dismissButton.addEventListener("click", () => overlay.remove());

        const signupButton = document.createElement("button");
        signupButton.type = "button";
        signupButton.className = "game-signup-reminder-confirm";
        signupButton.textContent = "Sign up";
        signupButton.addEventListener("click", () => {
            overlay.remove();
            showGameSignupForm();
        });

        actions.append(dismissButton, signupButton);
        dialog.append(heading, description, actions);
        overlay.appendChild(dialog);
        document.body.appendChild(overlay);
        signupButton.focus();
    }

    function showGameSignupForm() {
        if (document.getElementById("gameSignupFormOverlay")) return;

        if (!document.getElementById("gameSignupFormStyles")) {
            const style = document.createElement("style");
            style.id = "gameSignupFormStyles";
            style.textContent = `
                .game-signup-form-overlay {
                    position: fixed;
                    inset: 0;
                    z-index: 2147483646;
                    display: grid;
                    place-items: center;
                    padding: 20px;
                    background: rgba(0, 0, 0, 0.68);
                    backdrop-filter: blur(5px);
                }
                .game-signup-form-dialog {
                    width: min(400px, 100%);
                    max-height: calc(100vh - 40px);
                    overflow-y: auto;
                    padding: 25px;
                    border: 1px solid var(--accent);
                    border-radius: 16px;
                    background: var(--header, var(--background-2));
                    color: var(--text);
                    box-shadow: 0 0 35px var(--shadow);
                    backdrop-filter: blur(15px);
                }
                .game-signup-form-header {
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    gap: 12px;
                    margin-bottom: 16px;
                }
                .game-signup-form-header h2 {
                    margin: 0;
                    color: var(--title);
                    font-size: 21px;
                }
                .game-signup-form-close {
                    width: 34px;
                    height: 34px;
                    border: 0;
                    border-radius: 7px;
                    background: transparent;
                    color: var(--text);
                    cursor: pointer;
                    font-size: 20px;
                }
                .game-signup-form-close:hover {
                    background: rgba(255, 255, 255, 0.1);
                }
                .game-signup-form-description {
                    margin: 0 0 18px;
                    line-height: 1.5;
                }
                .game-signup-form-fields {
                    display: grid;
                    gap: 8px;
                }
                .game-signup-form-fields label {
                    margin-top: 6px;
                    color: var(--text);
                    font-size: 14px;
                    font-weight: 600;
                }
                .game-signup-form-fields input {
                    width: 100%;
                    min-height: 42px;
                    box-sizing: border-box;
                    padding: 9px 11px;
                    border: 1px solid color-mix(in srgb, var(--text) 24%, transparent);
                    border-radius: 7px;
                    outline-color: var(--accent);
                    background: var(--background-1);
                    color: var(--text);
                    font: inherit;
                }
                .game-signup-form-submit {
                    min-height: 42px;
                    margin-top: 10px;
                    border: 0;
                    border-radius: 7px;
                    background: var(--accent);
                    color: var(--background-1);
                    cursor: pointer;
                    font: inherit;
                    font-weight: 700;
                }
                .game-signup-form-submit:disabled {
                    cursor: wait;
                    opacity: 0.65;
                }
                .game-signup-form-status {
                    min-height: 1.4em;
                    margin: 10px 0 0;
                    color: var(--text);
                    font-size: 13px;
                    line-height: 1.4;
                }
            `;
            document.head.appendChild(style);
        }

        const overlay = document.createElement("div");
        overlay.id = "gameSignupFormOverlay";
        overlay.className = "game-signup-form-overlay";
        overlay.setAttribute("role", "dialog");
        overlay.setAttribute("aria-modal", "true");
        overlay.setAttribute("aria-labelledby", "gameSignupFormTitle");

        const dialog = document.createElement("section");
        dialog.className = "game-signup-form-dialog";

        const header = document.createElement("div");
        header.className = "game-signup-form-header";

        const heading = document.createElement("h2");
        heading.id = "gameSignupFormTitle";
        heading.textContent = "Create Account";

        const closeButton = document.createElement("button");
        closeButton.type = "button";
        closeButton.className = "game-signup-form-close";
        closeButton.setAttribute("aria-label", "Close sign up");
        closeButton.textContent = "×";
        closeButton.addEventListener("click", () => overlay.remove());
        header.append(heading, closeButton);

        const description = document.createElement("p");
        description.className = "game-signup-form-description";
        description.textContent = "Create an account to save your game stats, likes, and favorites.";

        const form = document.createElement("form");
        form.className = "game-signup-form-fields";

        const usernameLabel = document.createElement("label");
        usernameLabel.htmlFor = "gameSignupUsername";
        usernameLabel.textContent = "Username";
        const usernameInput = document.createElement("input");
        usernameInput.id = "gameSignupUsername";
        usernameInput.name = "username";
        usernameInput.type = "text";
        usernameInput.autocomplete = "username";
        usernameInput.placeholder = "Choose a username";
        usernameInput.required = true;

        const emailLabel = document.createElement("label");
        emailLabel.htmlFor = "gameSignupEmail";
        emailLabel.textContent = "Email";
        const emailInput = document.createElement("input");
        emailInput.id = "gameSignupEmail";
        emailInput.name = "email";
        emailInput.type = "email";
        emailInput.autocomplete = "email";
        emailInput.placeholder = "Enter your email";
        emailInput.required = true;

        const passwordLabel = document.createElement("label");
        passwordLabel.htmlFor = "gameSignupPassword";
        passwordLabel.textContent = "Password";
        const passwordInput = document.createElement("input");
        passwordInput.id = "gameSignupPassword";
        passwordInput.name = "password";
        passwordInput.type = "password";
        passwordInput.autocomplete = "new-password";
        passwordInput.placeholder = "Create a password";
        passwordInput.required = true;

        const submitButton = document.createElement("button");
        submitButton.type = "submit";
        submitButton.className = "game-signup-form-submit";
        submitButton.textContent = "Create Account";

        const status = document.createElement("p");
        status.className = "game-signup-form-status";
        status.setAttribute("role", "status");
        status.setAttribute("aria-live", "polite");

        form.append(
            usernameLabel,
            usernameInput,
            emailLabel,
            emailInput,
            passwordLabel,
            passwordInput,
            submitButton,
            status
        );
        form.addEventListener("submit", async event => {
            event.preventDefault();
            const supabase = getSupabase();
            if (!supabase) {
                status.textContent = "Sign up is unavailable right now. Please try again.";
                return;
            }

            submitButton.disabled = true;
            status.textContent = "Creating your account...";

            try {
                const { error } = await supabase.auth.signUp({
                    email: emailInput.value.trim(),
                    password: passwordInput.value,
                    options: {
                        data: { username: usernameInput.value.trim() }
                    }
                });

                if (error) {
                    status.textContent = error.message;
                    return;
                }

                status.textContent = "Account created! Check your email if confirmation is required.";
                form.reset();
            } catch (error) {
                status.textContent = error.message || "Could not create your account. Please try again.";
            } finally {
                submitButton.disabled = false;
            }
        });

        dialog.append(header, description, form);
        overlay.appendChild(dialog);
        overlay.addEventListener("click", event => {
            if (event.target === overlay) overlay.remove();
        });
        document.body.appendChild(overlay);
        usernameInput.focus();
    }

    async function setupGameNotifications() {
        const supabase = getSupabase();
        if (!supabase) return;

        try {
            const { data: { user }, error } = await supabase.auth.getUser();
            if (error || !user) return;
            if (gameNotificationUserId === user.id) return;

            if (gameNotificationChannel) {
                await supabase.removeChannel(gameNotificationChannel);
            }

            const { data: coinData } = await supabase
                .from("user_coins")
                .select("coins")
                .eq("user_id", user.id)
                .maybeSingle();
            let lastCoinBalance = coinData ? Number(coinData.coins) || 0 : null;

            gameNotificationUserId = user.id;
            gameNotificationChannel = supabase
                .channel(`game-notifications-${user.id}`)
                .on("postgres_changes", {
                    event: "UPDATE",
                    schema: "public",
                    table: "user_coins",
                    filter: `user_id=eq.${user.id}`
                }, coinEvent => {
                    const newBalance = Number(coinEvent.new?.coins) || 0;
                    const coinsEarned = lastCoinBalance === null
                        ? 0
                        : newBalance - lastCoinBalance;
                    lastCoinBalance = newBalance;

                    if (coinsEarned > 0) {
                        showGameToast(`+${coinsEarned} coin${coinsEarned === 1 ? "" : "s"}`, "", "coin");
                    }
                })
                .on("postgres_changes", {
                    event: "INSERT",
                    schema: "public",
                    table: "user_coins",
                    filter: `user_id=eq.${user.id}`
                }, coinEvent => {
                    const newBalance = Number(coinEvent.new?.coins) || 0;
                    const coinsEarned = newBalance - (lastCoinBalance || 0);
                    lastCoinBalance = newBalance;

                    if (coinsEarned > 0) {
                        showGameToast(`+${coinsEarned} coin${coinsEarned === 1 ? "" : "s"}`, "", "coin");
                    }
                })
                .subscribe();
        } catch (error) {
            console.error("Game notifications could not be initialized:", error);
        }
    }

    setupGameNotifications();
    const supabase = getSupabase();
    if (supabase) {
        supabase.auth.onAuthStateChange(event => {
            if (event === "SIGNED_IN") {
                window.setTimeout(setupGameNotifications, 0);
            } else if (event === "SIGNED_OUT" && gameNotificationChannel) {
                const channel = gameNotificationChannel;
                gameNotificationChannel = null;
                gameNotificationUserId = null;
                window.setTimeout(() => supabase.removeChannel(channel), 0);
            }
        });
    }

    function readSessionValue(key) {
        try {
            return sessionStorage.getItem(key);
        } catch (_) {
            return null;
        }
    }

    function writeSessionValue(key, value) {
        try {
            sessionStorage.setItem(key, value);
        } catch (_) {}
    }

    let signupReminderSeconds = Number(readSessionValue(signupReminderStorageKey)) || 0;
    let signupReminderShown = readSessionValue(signupReminderShownKey) === "true";
    let signupAuthCheckPending = false;

    window.setInterval(async () => {
        if (
            document.visibilityState !== "visible" ||
            !document.hasFocus() ||
            signupReminderShown
        ) return;

        signupReminderSeconds += 1;
        writeSessionValue(signupReminderStorageKey, String(signupReminderSeconds));

        if (signupReminderSeconds < signupReminderAfterSeconds || signupAuthCheckPending) return;

        const authClient = getSupabase();
        if (!authClient) return;

        signupAuthCheckPending = true;
        try {
            const { data: { session }, error } = await authClient.auth.getSession();
            if (error) return;

            signupReminderShown = true;
            writeSessionValue(signupReminderShownKey, "true");

            if (!session?.user) {
                showSignupReminder();
            }
        } finally {
            signupAuthCheckPending = false;
        }
    }, 1000);

    const currentScript = document.currentScript;
    if (currentScript && currentScript.src) {
        const commentsScript = document.createElement("script");
        commentsScript.src = new URL("comments.js", currentScript.src).href;
        document.head.appendChild(commentsScript);

        const localGamePageScript = document.createElement("script");
        localGamePageScript.src = new URL("local-game-page.js", currentScript.src).href;
        document.head.appendChild(localGamePageScript);

        const messageNotificationsScript = document.createElement("script");
        messageNotificationsScript.src = new URL("game-message-notifications.js", currentScript.src).href;
        document.head.appendChild(messageNotificationsScript);
    }

    if (!gameId) {
        console.warn(`⏱️ Could not determine game ID for "${window.location.pathname}".`);
        return;
    }

    // =========================================
    // TIMER & LOCKS
    // =========================================

    let lastSaveTime = Date.now();
    let pendingPlaytimeSeconds = 0;
    let isSaving = false;
    let lastQuestHeartbeatAttempt = 0;

    function getSupabase() {
        if (typeof supabaseClient === "undefined") {
            console.warn("⏱️ Supabase client isn't loaded.");
            return null;
        }
        return supabaseClient;
    }

    // =========================================
    // SAVE PLAYTIME
    // =========================================

    function collectPlaytime(now) {
        const seconds = Math.floor((now - lastSaveTime) / 1000);
        if (seconds > 0) {
            pendingPlaytimeSeconds += seconds;
        }
        lastSaveTime = now;
    }

    async function savePlaytime(forceCollect = false) {
        const now = Date.now();
        if (forceCollect || isGameActive()) {
            collectPlaytime(now);
        } else {
            lastSaveTime = now;
            return;
        }

        if (isSaving || pendingPlaytimeSeconds <= 0) return;

        const supabase = getSupabase();
        if (!supabase) return;

        isSaving = true;
        const seconds = pendingPlaytimeSeconds;

        try {
            // Check auth user
            const { data: { session }, error: authError } = await supabase.auth.getSession();

            if (authError || !session?.user) {
                pendingPlaytimeSeconds = Math.max(0, pendingPlaytimeSeconds - seconds);
                return;
            }

            // Execute RPC call
            const { error: rpcError } = await supabase.rpc("add_game_playtime_with_daily", {
                p_game_id: gameId,
                p_seconds: seconds
            });

            if (rpcError) {
                console.error("⏱️ RPC Save Error:", rpcError.message);
                // Keep the pending seconds so the next active loop can retry them.
                return;
            }

            // Preserve any active time collected while the request was in flight.
            pendingPlaytimeSeconds = Math.max(0, pendingPlaytimeSeconds - seconds);
            console.log(`⏱️ Successfully saved +${seconds}s for ${gameId}`);

        } catch (err) {
            console.error("⏱️ Unexpected tracker error:", err);
        } finally {
            // ALWAYS release lock
            isSaving = false;
        }
    }

    // =========================================
    // SAFE LOOP (Recursive setTimeout prevents overlapping calls)
    // =========================================

    // =========================================
// TRACKER LOOP
// =========================================
function isGameActive() {
    return document.visibilityState === "visible" && document.hasFocus();
}
async function trackerLoop() {
    await savePlaytime();
    await trackQuestHeartbeat();
    setTimeout(trackerLoop, 5000);
}

async function trackQuestHeartbeat() {
    if (!isGameActive() || Date.now() - lastQuestHeartbeatAttempt < 15000) {
        return;
    }

    lastQuestHeartbeatAttempt = Date.now();
    const supabase = getSupabase();
    if (!supabase) return;

    try {
        const { data: { session }, error: authError } = await supabase.auth.getSession();
        if (authError) throw authError;
        if (!session?.user) return;

        const { error } = await supabase.rpc("track_quest_playtime", {
            p_game_id: gameId
        });
        if (error) {
            console.error("Quest playtime could not be recorded:", error);
        }
    } catch (error) {
        console.error("Quest playtime tracking failed:", error);
    }
}
    // Start loop
    trackerLoop();

    // =========================================
    // VISIBILITY & UNLOAD HANDLERS
    // =========================================

    document.addEventListener("visibilitychange", () => {
        if (document.visibilityState === "hidden") {
            savePlaytime(true);
        } else {
            // Reset anchor when returning to tab so background time isn't counted
            lastSaveTime = Date.now();
        }
    });

    window.addEventListener("blur", () => {
        savePlaytime(true);
    });

    window.addEventListener("focus", () => {
        lastSaveTime = Date.now();
    });

    window.addEventListener("pagehide", () => {
        savePlaytime(true);
    });

    console.log(`⏱️ Playtime tracking initialized for: ${gameId}`);

})();
