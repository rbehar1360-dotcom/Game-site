(() => {
    const canvas = document.getElementById("gameWheelCanvas");
    const spinButton = document.getElementById("spinGameWheel");
    const status = document.getElementById("gameWheelStatus");
    const wheel = document.getElementById("gameWheel");
    const toggleButton = document.getElementById("toggleGameWheel");
    const toggleLabel = document.getElementById("randomGameToggleLabel");

    if (
        !(canvas instanceof HTMLCanvasElement) ||
        !spinButton ||
        !status ||
        !wheel ||
        !toggleButton ||
        !toggleLabel
    ) {
        return;
    }

    toggleButton.addEventListener("click", () => {
        const isOpen = toggleButton.getAttribute("aria-expanded") !== "true";
        wheel.hidden = !isOpen;
        toggleButton.setAttribute("aria-expanded", String(isOpen));
        toggleLabel.textContent = isOpen ? "Close wheel" : "Random game";
    });

    const context = canvas.getContext("2d");
    if (!context) {
        spinButton.disabled = true;
        status.textContent = "The game wheel could not be loaded.";
        return;
    }

    const games = Array.from(
        document.querySelectorAll(".game-wrapper")
    ).flatMap(wrapper => {
        const link = wrapper.querySelector(".game-link");
        const title = wrapper.querySelector(".title")?.textContent?.trim();

        return link && title ? [{ title, url: link.href }] : [];
    });

    const sliceCount = Math.min(8, games.length);
    const colors = [
        "#00d5e8",
        "#7258ff",
        "#ff5d83",
        "#ffad43",
        "#22c98b",
        "#4278ff",
        "#e45bd1",
        "#45c8b0",
        "#ff755e",
        "#9473ff"
    ];
    const spinDuration = window.matchMedia("(prefers-reduced-motion: reduce)").matches
        ? 100
        : 4800;
    let isSpinning = false;

    function chooseWheelGames() {
        const shuffled = [...games];

        for (let index = shuffled.length - 1; index > 0; index -= 1) {
            const randomIndex = Math.floor(Math.random() * (index + 1));
            [shuffled[index], shuffled[randomIndex]] =
                [shuffled[randomIndex], shuffled[index]];
        }

        return shuffled.slice(0, sliceCount);
    }

    function drawWheel(wheelGames) {
        const { width, height } = canvas;
        const center = width / 2;
        const radius = center - 5;
        const sliceAngle = (Math.PI * 2) / wheelGames.length;

        context.clearRect(0, 0, width, height);
        context.save();
        context.translate(center, center);

        wheelGames.forEach((game, index) => {
            const startAngle = -Math.PI / 2 + index * sliceAngle;
            const endAngle = startAngle + sliceAngle;
            const middleAngle = startAngle + sliceAngle / 2;

            context.beginPath();
            context.moveTo(0, 0);
            context.arc(0, 0, radius, startAngle, endAngle);
            context.closePath();
            context.fillStyle = colors[index % colors.length];
            context.fill();
            context.strokeStyle = "rgba(10, 15, 35, 0.72)";
            context.lineWidth = 3;
            context.stroke();

            context.save();
            context.rotate(middleAngle);
            context.translate(radius * 0.65, 0);
            const textAngle = (middleAngle + Math.PI / 2 + Math.PI * 2) % (Math.PI * 2);
            const isUpsideDown = textAngle > Math.PI / 2 && textAngle < Math.PI * 1.5;
            context.rotate(Math.PI / 2 + (isUpsideDown ? Math.PI : 0));
            context.fillStyle = "#fff";
            context.font = "700 12px system-ui, sans-serif";
            context.textAlign = "center";
            context.textBaseline = "middle";

            let label = game.title;
            const maxLabelWidth = radius * 0.65 * sliceAngle * 0.82;
            while (context.measureText(label).width > maxLabelWidth && label.length > 4) {
                label = `${label.slice(0, -4).trimEnd()}...`;
            }

            context.fillText(label, 0, 0);
            context.restore();
        });

        context.restore();
        canvas.setAttribute(
            "aria-label",
            `Game wheel with ${wheelGames.map(game => game.title).join(", ")}`
        );
    }

    if (!games.length) {
        spinButton.disabled = true;
        status.textContent = "No games are available to spin for right now.";
        return;
    }

    drawWheel(chooseWheelGames());

    spinButton.addEventListener("click", () => {
        if (isSpinning) {
            return;
        }

        const wheelGames = chooseWheelGames();
        const winnerIndex = Math.floor(Math.random() * wheelGames.length);
        const winner = wheelGames[winnerIndex];
        const sliceDegrees = 360 / wheelGames.length;
        const landingDegrees =
            (360 - (winnerIndex + 0.5) * sliceDegrees + 360) % 360;
        const turns = 6 + Math.floor(Math.random() * 3);
        const rotationDegrees = turns * 360 + landingDegrees;

        isSpinning = true;
        spinButton.disabled = true;
        status.textContent = "Spinning... where will you land?";
        drawWheel(wheelGames);

        canvas.style.transition = "none";
        canvas.style.transform = "rotate(0deg)";
        canvas.offsetWidth;
        canvas.style.transition =
            `transform ${spinDuration}ms cubic-bezier(0.12, 0.78, 0.12, 1)`;
        canvas.style.transform = `rotate(${rotationDegrees}deg)`;

        window.setTimeout(() => {
            status.textContent = `The wheel picked ${winner.title}! Get ready...`;
            window.setTimeout(() => {
                window.location.assign(winner.url);
            }, 900);
        }, spinDuration);
    });
})();
