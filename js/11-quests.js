const questPeriods = ["daily", "weekly", "monthly"];
const questPeriodNames = {
    daily: "Daily",
    weekly: "Weekly",
    monthly: "Monthly"
};
const questMetricNames = {
    play_game_minutes: "Play a specific game",
    like_games: "Like different games",
    play_different_games: "Play different games",
    message_people: "Message different players",
    message_owner: "Message the owner"
};

const questGameNames = new Map();
document.querySelectorAll(".game-wrapper[data-game-id]").forEach(wrapper => {
    const gameId = wrapper.dataset.gameId;
    const gameName = wrapper.querySelector(".title")?.textContent?.trim();
    if (gameId && gameName) questGameNames.set(gameId.toLowerCase(), gameName);
});

const questsButton = document.getElementById("questsButton");
const questsOverlay = document.getElementById("questsOverlay");
const closeQuestsButton = document.getElementById("closeQuests");
const myQuestList = document.getElementById("myQuestList");
const myQuestStatus = document.getElementById("myQuestStatus");
const questPeriodTabs = Array.from(
    document.querySelectorAll(".quest-period-tab")
);
const ownerQuestStatus = document.getElementById("ownerQuestStatus");
const questTemplateEditor = document.getElementById("questTemplateEditor");
const questOwnerUser = document.getElementById("questOwnerUser");
const questOwnerPeriod = document.getElementById("questOwnerPeriod");
const questAutoAssign = document.getElementById("questAutoAssign");
const questOwnerAssignments = document.getElementById("ownerQuestAssignments");
const questBulkUsers = document.getElementById("questBulkUsers");

let activeQuestPeriod = "daily";
let playerQuests = [];
let playerIsAuthenticated = false;
let ownerQuestTemplates = [];
let playerQuestsLoading = false;

function questRpc(name, args) {
    if (typeof supabaseClient === "undefined") {
        throw new Error("Quest service is unavailable.");
    }
    return supabaseClient.rpc(name, args);
}

function setQuestStatus(element, message, isError = false) {
    if (!element) return;
    element.textContent = message;
    element.classList.toggle("error", isError);
}

function makeQuestElement(tag, className, text) {
    const element = document.createElement(tag);
    if (className) element.className = className;
    if (text !== undefined) element.textContent = text;
    return element;
}

function getQuestGameName(gameId) {
    if (!gameId) return "a game";
    return questGameNames.get(gameId.toLowerCase()) ||
        gameId.replace(/[-_]/g, " ").replace(/\b\w/g, character => character.toUpperCase());
}

function resolveQuestText(quest, value) {
    return String(value || "").replace(/\{game\}/g, getQuestGameName(quest.game_id));
}

function getQuestMetricUnit(metric) {
    switch (metric) {
        case "play_game_minutes": return "min";
        case "like_games": return "likes";
        case "play_different_games": return "games";
        case "message_people": return "people";
        case "message_owner": return "message";
        default: return "steps";
    }
}

function getQuestProgressLabel(quest) {
    const unit = getQuestMetricUnit(quest.metric);
    return `${Number(quest.progress).toLocaleString()} / ${Number(quest.target).toLocaleString()} ${unit}`;
}

function renderPlayerQuests() {
    if (!myQuestList) return;
    myQuestList.replaceChildren();

    if (!playerIsAuthenticated) {
        myQuestList.appendChild(
            makeQuestElement("p", "quest-empty", "Sign in to see your quests.")
        );
        return;
    }

    const visibleQuests = playerQuests.filter(
        quest => quest.period === activeQuestPeriod
    );

    if (!visibleQuests.length) {
        const empty = makeQuestElement(
            "p",
            "quest-empty",
            "No quests are assigned to you for this period yet. Check back later!"
        );
        myQuestList.appendChild(empty);
        return;
    }

    visibleQuests.forEach(quest => {
        const target = Number(quest.target);
        const progress = Math.min(Number(quest.progress), target);
        const card = makeQuestElement("article", "quest-card");
        const heading = makeQuestElement("div", "quest-card-heading");
        const questTitle = resolveQuestText(quest, quest.title);
        const title = makeQuestElement(
            "h3",
            "quest-title",
            questTitle
        );
        const reward = makeQuestElement(
            "span",
            "quest-reward",
            `🪙 ${Number(quest.reward).toLocaleString()}`
        );
        heading.append(title, reward);

        const description = makeQuestElement(
            "p",
            "quest-description",
            resolveQuestText(quest, quest.description)
        );
        const progressText = makeQuestElement(
            "div",
            "quest-progress-text",
            getQuestProgressLabel(quest)
        );
        const progressBar = document.createElement("progress");
        progressBar.className = "quest-progress-bar";
        progressBar.max = target;
        progressBar.value = progress;
        progressBar.setAttribute(
            "aria-label",
            `${questTitle}: ${getQuestProgressLabel(quest)}`
        );

        const footer = makeQuestElement("div", "quest-card-footer");
        const deadline = makeQuestElement(
            "span",
            "quest-deadline",
            `Resets ${new Date(`${quest.period_end}T00:00:00Z`).toLocaleDateString(
                undefined,
                { timeZone: "UTC" }
            )}`
        );
        footer.appendChild(deadline);

        if (quest.claimed_at) {
            footer.appendChild(
                makeQuestElement("span", "quest-claimed", "✓ Coins claimed")
            );
            card.classList.add("is-claimed");
        } else if (quest.completed_at) {
            card.classList.add("is-complete");
            const claimButton = makeQuestElement(
                "button",
                "quest-claim-button",
                `Claim ${Number(quest.reward).toLocaleString()} coins`
            );
            claimButton.type = "button";
            claimButton.addEventListener("click", async () => {
                claimButton.disabled = true;
                try {
                    const { data: amount, error } = await questRpc(
                        "claim_quest_reward",
                        { p_quest_id: quest.id }
                    );
                    if (error) throw error;
                    if (!Number.isSafeInteger(Number(amount)) || Number(amount) < 1) {
                        throw new TypeError("The reward response was invalid.");
                    }
                    await refreshQuestCoinBalance();
                    setQuestStatus(
                        myQuestStatus,
                        `Quest complete! ${Number(amount).toLocaleString()} coins added to your balance.`
                    );
                    await loadPlayerQuests();
                } catch (error) {
                    console.error("Could not claim quest reward:", error);
                    setQuestStatus(
                        myQuestStatus,
                        error.message || "Could not claim this quest reward.",
                        true
                    );
                    claimButton.disabled = false;
                }
            });
            footer.appendChild(claimButton);
        } else {
            footer.appendChild(
                makeQuestElement("span", "quest-in-progress", "In progress")
            );
        }

        card.append(heading, description, progressText, progressBar, footer);
        myQuestList.appendChild(card);
    });
}

async function refreshQuestCoinBalance() {
    const { data: { session }, error: authError } =
        await supabaseClient.auth.getSession();
    if (authError) throw authError;
    const user = session?.user;
    if (!user) throw new Error("Please sign in again to refresh your balance.");

    const { data, error } = await supabaseClient
        .from("user_coins")
        .select("coins")
        .eq("user_id", user.id)
        .maybeSingle();
    if (error) throw error;

    const coins = Number(data?.coins || 0);
    const balance = document.getElementById("coinBalance");
    if (balance) balance.textContent = coins.toLocaleString();
}

async function loadPlayerQuests(showLoading = true) {
    if (!myQuestList || !myQuestStatus) return;
    if (playerQuestsLoading) return;
    playerQuestsLoading = true;
    if (showLoading) {
        setQuestStatus(myQuestStatus, "Loading your quests...");
        myQuestList.replaceChildren();
    }

    try {
        const { data: { session }, error: authError } =
            await supabaseClient.auth.getSession();
        if (authError) throw authError;
        const user = session?.user;
        if (!user) {
            playerIsAuthenticated = false;
            playerQuests = [];
            setQuestStatus(myQuestStatus, "Log in to receive and complete quests.");
            renderPlayerQuests();
            return;
        }
        playerIsAuthenticated = true;

        const { data, error } = await questRpc("get_my_quests");
        if (error) throw error;
        if (!Array.isArray(data)) {
            throw new TypeError("The quest list returned an invalid response.");
        }

        playerQuests = data;
        setQuestStatus(
            myQuestStatus,
            data.length ? "Complete quests to earn coins. Progress saves automatically." :
                "No quests are assigned to you yet."
        );
        renderPlayerQuests();
    } catch (error) {
        console.error("Could not load quests:", error);
        playerQuests = [];
        setQuestStatus(
            myQuestStatus,
            `Could not load quests. Apply sql/migrations/20261223_game_quests.sql and sql/migrations/20261224_quest_refresh_and_access.sql in order if needed, then refresh. ${error.message || ""}`,
            true
        );
        renderPlayerQuests();
    } finally {
        playerQuestsLoading = false;
    }
}

if (questsButton && questsOverlay) {
    questsButton.addEventListener("click", async () => {
        questsOverlay.hidden = false;
        await loadPlayerQuests();
    });
}

if (closeQuestsButton && questsOverlay) {
    closeQuestsButton.addEventListener("click", () => {
        questsOverlay.hidden = true;
    });
}

if (questsOverlay) {
    questsOverlay.addEventListener("click", event => {
        if (event.target === questsOverlay) questsOverlay.hidden = true;
    });
}

window.setInterval(() => {
    if (questsOverlay && !questsOverlay.hidden && !playerQuestsLoading) {
        loadPlayerQuests(false);
    }
}, 15000);

questPeriodTabs.forEach(tab => {
    tab.addEventListener("click", () => {
        activeQuestPeriod = tab.dataset.period;
        questPeriodTabs.forEach(periodTab => {
            const selected = periodTab === tab;
            periodTab.classList.toggle("active", selected);
            periodTab.setAttribute("aria-selected", String(selected));
        });
        renderPlayerQuests();
    });
});

function createQuestSelect(labelText, options, currentValue) {
    const label = makeQuestElement("label", "quest-template-field");
    label.appendChild(makeQuestElement("span", "", labelText));
    const select = document.createElement("select");
    options.forEach(({ value, label: optionLabel }) => {
        const option = document.createElement("option");
        option.value = value;
        option.textContent = optionLabel;
        select.appendChild(option);
    });
    select.value = currentValue;
    label.appendChild(select);
    return { label, control: select };
}

function createQuestInput(labelText, type, value, options = {}) {
    const label = makeQuestElement("label", "quest-template-field");
    label.appendChild(makeQuestElement("span", "", labelText));
    const input = document.createElement("input");
    input.type = type;
    input.value = value ?? "";
    if (options.min !== undefined) input.min = String(options.min);
    if (options.max !== undefined) input.max = String(options.max);
    if (options.step !== undefined) input.step = String(options.step);
    if (options.required) input.required = true;
    label.appendChild(input);
    return { label, control: input };
}

function renderQuestTemplateEditor(template = null) {
    if (!questTemplateEditor) return;
    questTemplateEditor.replaceChildren();
    questTemplateEditor.hidden = false;

    const form = document.createElement("form");
    form.className = "quest-template-form";
    const heading = makeQuestElement(
        "h4",
        "",
        template ? "Edit quest template" : "Create quest template"
    );
    const title = createQuestInput("Title", "text", template?.title || "", {
        max: 80,
        required: true
    });
    title.control.maxLength = 80;
    const description = createQuestInput(
        "Description",
        "text",
        template?.description || "",
        { max: 240, required: true }
    );
    description.control.maxLength = 240;
    const period = createQuestSelect(
        "Period",
        questPeriods.map(value => ({ value, label: questPeriodNames[value] })),
        template?.period || "daily"
    );
    const metric = createQuestSelect(
        "Goal type",
        Object.entries(questMetricNames).map(([value, label]) => ({ value, label })),
        template?.metric || "play_game_minutes"
    );
    const game = createQuestSelect(
        "Target game (blank picks one randomly)",
        [
            { value: "", label: "Random game" },
            ...Array.from(questGameNames.entries())
                .map(([value, label]) => ({ value, label }))
                .sort((left, right) => left.label.localeCompare(right.label))
        ],
        template?.game_id || ""
    );
    const target = createQuestInput(
        "Goal amount",
        "number",
        template?.target || 15,
        { min: 1, max: 10000, step: 1, required: true }
    );
    const reward = createQuestInput(
        "Coins (daily ≤5, weekly ≤25, monthly ≤100)",
        "number",
        template?.reward || 5,
        { min: 1, max: 100, step: 1, required: true }
    );
    const active = createQuestInput(
        "Available for random assignment",
        "checkbox",
        "",
        {}
    );
    active.control.checked = template ? template.active : true;
    const buttons = makeQuestElement("div", "quest-template-buttons");
    const saveButton = makeQuestElement("button", "", "Save template");
    saveButton.type = "submit";
    const cancelButton = makeQuestElement("button", "secondary", "Cancel");
    cancelButton.type = "button";
    cancelButton.addEventListener("click", () => {
        questTemplateEditor.hidden = true;
        questTemplateEditor.replaceChildren();
    });
    buttons.append(saveButton, cancelButton);

    form.append(
        heading,
        title.label,
        description.label,
        period.label,
        metric.label,
        game.label,
        target.label,
        reward.label,
        active.label,
        buttons
    );

    form.addEventListener("submit", async event => {
        event.preventDefault();
        const questTarget = Number(target.control.value);
        const questReward = Number(reward.control.value);
        if (
            !Number.isSafeInteger(questTarget) || questTarget < 1 ||
            !Number.isSafeInteger(questReward) || questReward < 1
        ) {
            setQuestStatus(ownerQuestStatus, "Enter whole numbers for the goal and reward.", true);
            return;
        }

        saveButton.disabled = true;
        try {
            const { error } = await questRpc("admin_save_quest_template", {
                p_template_id: template?.id || null,
                p_period: period.control.value,
                p_title: title.control.value.trim(),
                p_description: description.control.value.trim(),
                p_metric: metric.control.value,
                p_target: questTarget,
                p_reward: questReward,
                p_active: active.control.checked,
                p_game_id: metric.control.value === "play_game_minutes"
                    ? game.control.value || null
                    : null
            });
            if (error) throw error;
            questTemplateEditor.hidden = true;
            await loadOwnerQuestControl();
            setQuestStatus(ownerQuestStatus, "Quest template saved.");
        } catch (error) {
            console.error("Could not save quest template:", error);
            setQuestStatus(
                ownerQuestStatus,
                error.message || "Could not save the quest template.",
                true
            );
            saveButton.disabled = false;
        }
    });

    questTemplateEditor.appendChild(form);
    title.control.focus();
}

function renderQuestTemplates() {
    if (!questOwnerAssignments) return;
    let templateList = document.getElementById("questTemplateList");
    if (!templateList) {
        templateList = makeQuestElement("div", "quest-template-list");
        templateList.id = "questTemplateList";
        questOwnerAssignments.before(templateList);
    }
    templateList.replaceChildren();

    ownerQuestTemplates.forEach(template => {
        const card = makeQuestElement("article", "quest-template-card");
        const details = makeQuestElement("div", "quest-template-details");
        const title = makeQuestElement(
            "strong",
            "",
            `${questPeriodNames[template.period]} · ${resolveQuestText(template, template.title)}`
        );
        const objective = template.metric === "play_game_minutes"
            ? `Play ${template.game_id ? getQuestGameName(template.game_id) : "a random game"}`
            : questMetricNames[template.metric];
        const description = makeQuestElement(
            "p",
            "",
            `${resolveQuestText(template, template.description)} Goal: ${template.target} ${getQuestMetricUnit(template.metric)} · ${objective} · ${template.reward} coins`
        );
        const state = makeQuestElement(
            "span",
            template.active ? "quest-template-active" : "quest-template-inactive",
            template.active ? "Available" : "Disabled"
        );
        details.append(title, description, state);

        const actions = makeQuestElement("div", "quest-template-actions");
        const edit = makeQuestElement("button", "", "Edit");
        edit.type = "button";
        edit.addEventListener("click", () => renderQuestTemplateEditor(template));
        const remove = makeQuestElement("button", "danger", "Delete");
        remove.type = "button";
        remove.addEventListener("click", async () => {
            if (!window.confirm(`Delete "${template.title}"? Used templates cannot be deleted; disable them instead.`)) {
                return;
            }
            remove.disabled = true;
            try {
                const { error } = await questRpc("admin_delete_quest_template", {
                    p_template_id: template.id
                });
                if (error) throw error;
                await loadOwnerQuestControl();
                setQuestStatus(ownerQuestStatus, "Quest template deleted.");
            } catch (error) {
                console.error("Could not delete quest template:", error);
                setQuestStatus(
                    ownerQuestStatus,
                    error.message || "Could not delete this template. Disable it if it has been assigned.",
                    true
                );
                remove.disabled = false;
            }
        });
        actions.append(edit, remove);
        card.append(details, actions);
        templateList.appendChild(card);
    });
}

function renderOwnerQuestAssignments(assignments) {
    if (!questOwnerAssignments) return;
    questOwnerAssignments.replaceChildren();

    if (!assignments.length) {
        questOwnerAssignments.appendChild(
            makeQuestElement("p", "quest-empty", "No quest assignments found.")
        );
        return;
    }

    assignments.forEach(assignment => {
        const card = makeQuestElement("article", "quest-owner-card");
        const heading = makeQuestElement("div", "quest-owner-card-heading");
        heading.append(
            makeQuestElement(
                "strong",
                "",
                `${assignment.username} · ${questPeriodNames[assignment.period]}`
            ),
            makeQuestElement("span", "quest-reward", `🪙 ${assignment.reward}`)
        );
        const details = makeQuestElement(
            "p",
            "quest-description",
            `${resolveQuestText(assignment, assignment.title)} — ${resolveQuestText(assignment, assignment.description)}${assignment.access_enabled === false ? " · Quest access disabled" : ""}`
        );
        const target = Number(assignment.target);
        const progress = Math.min(Number(assignment.progress), target);
        const progressText = makeQuestElement(
            "div",
            "quest-progress-text",
            `${progress} / ${target} ${getQuestMetricUnit(assignment.metric)} · ${assignment.period_start}`
        );
        const progressBar = document.createElement("progress");
        progressBar.className = "quest-progress-bar";
        progressBar.max = target;
        progressBar.value = progress;
        const footer = makeQuestElement("div", "quest-card-footer");
        footer.appendChild(makeQuestElement(
            "span",
            assignment.revoked_at ? "quest-template-inactive" :
                assignment.claimed_at ? "quest-claimed" :
                assignment.completed_at ? "quest-template-active" : "quest-in-progress",
            assignment.revoked_at ? "Revoked" :
                assignment.claimed_at ? "Claimed" :
                assignment.completed_at ? "Complete" : "In progress"
        ));
        if (!assignment.claimed_at && !assignment.revoked_at) {
            const remove = makeQuestElement("button", "danger", "Remove assignment");
            remove.type = "button";
            remove.addEventListener("click", async () => {
                if (!window.confirm(`Remove ${assignment.username}'s "${assignment.title}" quest?`)) {
                    return;
                }
                remove.disabled = true;
                try {
                    const { error } = await questRpc("admin_delete_quest_assignment", {
                        p_quest_id: assignment.id
                    });
                    if (error) throw error;
                    await loadOwnerQuestAssignments();
                    setQuestStatus(ownerQuestStatus, "Quest assignment removed.");
                } catch (error) {
                    console.error("Could not remove quest assignment:", error);
                    setQuestStatus(
                        ownerQuestStatus,
                        error.message || "Could not remove this quest assignment.",
                        true
                    );
                    remove.disabled = false;
                }
            });
            footer.appendChild(remove);
        }
        card.append(heading, details, progressText, progressBar, footer);
        questOwnerAssignments.appendChild(card);
    });
}

async function loadOwnerQuestAssignments() {
    if (!questOwnerAssignments) return;
    const selectedUserId = questOwnerUser?.value || null;
    const { data, error } = await questRpc("admin_list_quest_assignments", {
        p_user_id: selectedUserId
    });
    if (error) throw error;
    if (!Array.isArray(data)) {
        throw new TypeError("The quest assignment list returned invalid data.");
    }
    renderOwnerQuestAssignments(data);
    return data;
}

async function loadOwnerQuestControl() {
    if (!ownerQuestStatus) return;
    setQuestStatus(ownerQuestStatus, "Loading quest controls...");
    const refreshButton = document.getElementById("refreshOwnerQuests");
    if (refreshButton) refreshButton.disabled = true;

    try {
        const [
            { data: templates, error: templateError },
            { data: setting, error: settingError },
            { data: users, error: usersError }
        ] = await Promise.all([
            questRpc("admin_list_quest_templates"),
            questRpc("admin_get_quest_auto_assignment"),
            questRpc("admin_list_user_quest_access")
        ]);
        if (templateError) throw templateError;
        if (settingError) throw settingError;
        if (usersError) throw usersError;
        if (!Array.isArray(templates) || !Array.isArray(users)) {
            throw new TypeError("The owner quest response was invalid.");
        }

        ownerQuestTemplates = templates;
        if (questAutoAssign) questAutoAssign.checked = setting === true;
        const selectedBulkUsers = new Set(
            Array.from(questBulkUsers?.selectedOptions || [], option => option.value)
        );
        if (questBulkUsers) {
            questBulkUsers.replaceChildren();
            users.forEach(user => {
                if (!user.user_id) return;
                const option = document.createElement("option");
                option.value = user.user_id;
                option.textContent = `${user.username || "Player"} · ${user.access_enabled ? "access on" : "access revoked"}`;
                option.selected = selectedBulkUsers.has(user.user_id);
                questBulkUsers.appendChild(option);
            });
        }
        if (questOwnerUser) {
            const previousUserId = questOwnerUser.value;
            questOwnerUser.replaceChildren();
            const allUsers = document.createElement("option");
            allUsers.value = "";
            allUsers.textContent = "All players";
            questOwnerUser.appendChild(allUsers);
            users.forEach(user => {
                if (!user.user_id) return;
                const option = document.createElement("option");
                option.value = user.user_id;
                option.textContent = `${user.username || "Player"} · ${user.access_enabled ? "access on" : "access revoked"}`;
                questOwnerUser.appendChild(option);
            });
            questOwnerUser.value = users.some(
                user => user.user_id === previousUserId
            ) ? previousUserId : "";
        }
        renderQuestTemplates();
        await loadOwnerQuestAssignments();
        setQuestStatus(
            ownerQuestStatus,
            `${templates.length} templates · ${users.length} accounts. Automatic assignment is ${setting ? "on" : "off"}.`
        );
    } catch (error) {
        console.error("Could not load owner quest controls:", error);
        setQuestStatus(
            ownerQuestStatus,
            `Could not load quest controls. Apply sql/migrations/20261223_game_quests.sql and sql/migrations/20261224_quest_refresh_and_access.sql in order if needed, then refresh. ${error.message || ""}`,
            true
        );
    } finally {
        if (refreshButton) refreshButton.disabled = false;
    }
}

async function updateQuestAccess(enabled, userIds) {
    if (userIds && !userIds.length) {
        setQuestStatus(questAccessStatus, "Select at least one account.", true);
        return;
    }

    const targetLabel = userIds
        ? `${userIds.length} selected account${userIds.length === 1 ? "" : "s"}`
        : "all player accounts";
    if (!window.confirm(`${enabled ? "Restore" : "Revoke"} quest access for ${targetLabel}?${enabled ? "" : " Their unclaimed quests will be removed."}`)) {
        return;
    }

    setQuestStatus(questAccessStatus, `${enabled ? "Restoring" : "Revoking"} quest access...`);
    const buttons = [
        "selectAllQuestUsers",
        "clearQuestUsers",
        "revokeSelectedQuestAccess",
        "restoreSelectedQuestAccess",
        "revokeAllQuestAccess",
        "restoreAllQuestAccess"
    ].map(id => document.getElementById(id)).filter(Boolean);
    buttons.forEach(button => { button.disabled = true; });
    try {
        const { data, error } = await questRpc("admin_set_user_quest_access", {
            p_user_ids: userIds,
            p_enabled: enabled
        });
        if (error) throw error;
        if (!Number.isSafeInteger(Number(data)) || Number(data) < 0) {
            throw new TypeError("The quest access response was invalid.");
        }
        await loadOwnerQuestControl();
        setQuestStatus(
            questAccessStatus,
            `Quest access ${enabled ? "restored" : "revoked"} for ${Number(data).toLocaleString()} account${Number(data) === 1 ? "" : "s"}.`
        );
    } catch (error) {
        console.error("Could not update quest access:", error);
        setQuestStatus(
            questAccessStatus,
            error.message || "Could not update quest access.",
            true
        );
    } finally {
        buttons.forEach(button => { button.disabled = false; });
    }
}

const questAccessStatus = document.getElementById("questAccessStatus");
const selectAllQuestUsersButton = document.getElementById("selectAllQuestUsers");
if (selectAllQuestUsersButton) {
    selectAllQuestUsersButton.addEventListener("click", () => {
        Array.from(questBulkUsers?.options || []).forEach(option => {
            option.selected = true;
        });
    });
}

const clearQuestUsersButton = document.getElementById("clearQuestUsers");
if (clearQuestUsersButton) {
    clearQuestUsersButton.addEventListener("click", () => {
        Array.from(questBulkUsers?.options || []).forEach(option => {
            option.selected = false;
        });
    });
}

const revokeSelectedQuestAccessButton = document.getElementById("revokeSelectedQuestAccess");
if (revokeSelectedQuestAccessButton) {
    revokeSelectedQuestAccessButton.addEventListener("click", () => {
        updateQuestAccess(
            false,
            Array.from(questBulkUsers?.selectedOptions || [], option => option.value)
        );
    });
}

const restoreSelectedQuestAccessButton = document.getElementById("restoreSelectedQuestAccess");
if (restoreSelectedQuestAccessButton) {
    restoreSelectedQuestAccessButton.addEventListener("click", () => {
        updateQuestAccess(
            true,
            Array.from(questBulkUsers?.selectedOptions || [], option => option.value)
        );
    });
}

const revokeAllQuestAccessButton = document.getElementById("revokeAllQuestAccess");
if (revokeAllQuestAccessButton) {
    revokeAllQuestAccessButton.addEventListener("click", () => updateQuestAccess(false, null));
}

const restoreAllQuestAccessButton = document.getElementById("restoreAllQuestAccess");
if (restoreAllQuestAccessButton) {
    restoreAllQuestAccessButton.addEventListener("click", () => updateQuestAccess(true, null));
}

const newQuestTemplateButton = document.getElementById("newQuestTemplate");
if (newQuestTemplateButton) {
    newQuestTemplateButton.addEventListener("click", () => renderQuestTemplateEditor());
}

const refreshOwnerQuestsButton = document.getElementById("refreshOwnerQuests");
if (refreshOwnerQuestsButton) {
    refreshOwnerQuestsButton.addEventListener("click", loadOwnerQuestControl);
}

if (questOwnerUser) {
    questOwnerUser.addEventListener("change", async () => {
        try {
            await loadOwnerQuestAssignments();
        } catch (error) {
            console.error("Could not load quest assignments:", error);
            setQuestStatus(ownerQuestStatus, "Could not load quest assignments.", true);
        }
    });
}

if (questAutoAssign) {
    questAutoAssign.addEventListener("change", async () => {
        questAutoAssign.disabled = true;
        try {
            const { data, error } = await questRpc(
                "admin_set_quest_auto_assignment",
                { p_enabled: questAutoAssign.checked }
            );
            if (error) throw error;
            if (data !== questAutoAssign.checked) {
                throw new TypeError("The automatic assignment setting was not saved.");
            }
            setQuestStatus(
                ownerQuestStatus,
                `Automatic quest assignment is now ${data ? "on" : "off"}.`
            );
        } catch (error) {
            console.error("Could not update automatic quest assignment:", error);
            questAutoAssign.checked = !questAutoAssign.checked;
            setQuestStatus(
                ownerQuestStatus,
                error.message || "Could not update automatic assignment.",
                true
            );
        } finally {
            questAutoAssign.disabled = false;
        }
    });
}

const assignOwnerQuestsButton = document.getElementById("assignOwnerQuests");
if (assignOwnerQuestsButton) {
    assignOwnerQuestsButton.addEventListener("click", async () => {
        const userId = questOwnerUser?.value;
        if (!userId) {
            setQuestStatus(ownerQuestStatus, "Select a specific player before assigning quests.", true);
            return;
        }

        assignOwnerQuestsButton.disabled = true;
        const selectedPeriod = questOwnerPeriod?.value || "all";
        const periods = selectedPeriod === "all" ? questPeriods : [selectedPeriod];
        let totalAssigned = 0;
        try {
            for (const period of periods) {
                const { data, error } = await questRpc(
                    "admin_assign_random_quests",
                    { p_user_id: userId, p_period: period }
                );
                if (error) {
                    throw new Error(
                        `${questPeriodNames[period]} assignment failed after ${totalAssigned} quest(s): ${error.message}`
                    );
                }
                totalAssigned += Number(data) || 0;
            }
            await loadOwnerQuestAssignments();
            setQuestStatus(
                ownerQuestStatus,
                `${totalAssigned} random quest(s) assigned.`
            );
        } catch (error) {
            console.error("Could not assign random quests:", error);
            setQuestStatus(
                ownerQuestStatus,
                error.message || "Could not assign random quests.",
                true
            );
            try {
                await loadOwnerQuestAssignments();
            } catch (refreshError) {
                console.error("Could not refresh assignments after a partial assignment:", refreshError);
            }
        } finally {
            assignOwnerQuestsButton.disabled = false;
        }
    });
}

document.addEventListener("keydown", event => {
    if (event.key === "Escape" && questsOverlay && !questsOverlay.hidden) {
        questsOverlay.hidden = true;
    }
});
