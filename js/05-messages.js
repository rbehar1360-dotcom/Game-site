// PRIVATE MESSAGES
// =========================================

const messagesButton = document.getElementById("messagesButton");
const messagesOverlay = document.getElementById("messagesOverlay");
const closeMessages = document.getElementById("closeMessages");
const conversationList = document.getElementById("conversationList");
const privateMessages = document.getElementById("privateMessages");
const privateChatUsername = document.getElementById("privateChatUsername");
const privateChatStatus = document.getElementById("privateChatStatus");
const privateMessageForm = document.getElementById("privateMessageForm");
const privateMessageInput = document.getElementById("privateMessageInput");
const privateMessageSend = document.getElementById("privateMessageSend");
const unreadMessagesBadge = document.getElementById("unreadMessagesBadge");
const messageUserSearch = document.getElementById("messageUserSearch");
const enableMessageNotifications = document.getElementById("enableMessageNotifications");
const showBlockedUsersButton = document.getElementById("showBlockedUsers");
const blockedUsersList = document.getElementById("blockedUsersList");
const blockConversationUserButton = document.getElementById("blockConversationUser");
const reportConversationUserButton = document.getElementById("reportConversationUser");
const messageReportOverlay = document.getElementById("messageReportOverlay");
const messageReportForm = document.getElementById("messageReportForm");
const messageReportReason = document.getElementById("messageReportReason");
const messageReportError = document.getElementById("messageReportError");
const messageReportSubtitle = document.getElementById("messageReportSubtitle");
const submitMessageReportButton = document.getElementById("submitMessageReport");

let currentPrivateUser = null;
let privateMessagesChannel = null;
let typingTimeout = null;
let isTyping = false;
let audioContext = null;
let conversationData = [];
let conversationLoadSequence = 0;
let activeMessageUserId = null;
let messageNotifications = [];
let messageNotificationMenuOpen = false;
let unreadMessageRecords = [];
let blockedUserRecords = [];
const blockedUserIds = new Set();
let pendingMessageReport = null;
const inGameMessagePopupPreferenceKey = "gameHubInGameMessagePopups";

const GIF_PREFIX = "[[GIF]]";

const gifOptions = [
    { name: "Nope", url: "https://media.giphy.com/media/111ebonMs90YLu/giphy.gif" },
    { name: "Confused", url: "https://media.giphy.com/media/ICOgUNjpvO0PC/giphy.gif" },
    { name: "Laughing", url: "https://media.giphy.com/media/26ufdipQqU2lhNA4g/giphy.gif" },
    { name: "Excited", url: "https://media.giphy.com/media/5VKbvrjxpVJCM/giphy.gif" },
    { name: "Shocked", url: "https://media.giphy.com/media/l0MYt5jPR6QX5pnqM/giphy.gif" },
    { name: "Clap", url: "https://media.giphy.com/media/3o6Zt4HU9uwXmXSAuI/giphy.gif" },
    { name: "What", url: "https://media.giphy.com/media/3oEjI6SIIHBdRxXI40/giphy.gif" },
    { name: "Happy", url: "https://media.giphy.com/media/8fen5LSZcHQ5O/giphy.gif" },
    { name: "Cry", url: "https://media.giphy.com/media/xT9IgG50Fb7Mi0prBC/giphy.gif" }
];

const emojiCategories = {
    "Smileys": [
        "😀","😃","😄","😁","😆","😅","😂","🤣","😊","😇","🙂","🙃","😉","😌","😍","🥰","😘","😗","😙","😚","😋","😛","😝","😜","🤪","🤨","🧐","🤓","😎","🤩","🥳","😏","😒","😞","😔","😟","😕","🙁","☹️","😣","😖","😫","😩","🥺","😢","😭","😤","😠","😡","🤬","🤯","😳","🥵","🥶","😱","😨","😰","😥","😓","🤗","🤔","🫡","🤭","🤫","🤥","😶","😐","😑","😬","🙄","😯","😦","😧","😮","😲","🥱","😴","🤤","😪","😵","🤐","🤑","🤠","😈","👿","🤡","👻","💀","👽","🤖","🎃"
    ],
    "Gestures": [
        "👍","👎","👌","✌️","🤞","🤟","🤘","🤙","👈","👉","👆","👇","☝️","✋","🤚","🖐️","🖖","👋","🤏","💪","🙏","👏","🙌","👐","🤝","🫶","👊","✍️","💅","🤳"
    ],
    "Hearts": [
        "❤️","🧡","💛","💚","💙","💜","🖤","🤍","🤎","💔","❣️","💕","💞","💓","💗","💖","💘","💝","💟","❤️‍🔥","💯","✨","💫","⭐","🌟","🔥"
    ],
    "Games": [
        "🎮","🕹️","🎯","🏆","🥇","🥈","🥉","🎲","⚽","🏀","🏈","⚾","🎸","🎧","🎵","🎶","💻","🖥️","📱","⌨️","🖱️","🚀","💎","💰","🎁","🎉","🎊"
    ],
    "Symbols": [
        "✅","❌","⚡","❗","❓","‼️","⁉️","⭕","🚫","🔴","🟠","🟡","🟢","🔵","🟣","⚫","⚪","🟤","🔺","🔻","▶️","⏸️","⏩","⏪","🔔","🔕","✔️","☑️","♻️","⚠️"
    ]
};

function safeUser(user) {
    return user && user.id ? user : null;
}

async function refreshBlockedUsers() {
    const user = await getCurrentUser();
    if (!safeUser(user)) {
        blockedUserRecords = [];
        blockedUserIds.clear();
        renderBlockedUsers();
        return false;
    }

    const { data, error } = await supabaseClient.rpc("get_my_blocked_users");
    if (error) {
        console.error("Could not load blocked users:", error);
        if (blockedUsersList) {
            blockedUsersList.innerHTML =
                `<div class="messages-loading">Could not load blocked users.</div>`;
        }
        return false;
    }

    blockedUserRecords = (data || []).filter(record => record?.blocked_user_id);
    blockedUserIds.clear();
    blockedUserRecords.forEach(record =>
        blockedUserIds.add(String(record.blocked_user_id))
    );
    renderBlockedUsers();
    window.dispatchEvent(new Event("gamehub:blocked-users-refresh"));
    return true;
}

window.isMessageUserBlocked = userId =>
    Boolean(userId && blockedUserIds.has(String(userId)));
window.refreshMessageBlockList = refreshBlockedUsers;

function setPrivateChatSafetyActions() {
    const targetId = currentPrivateUser?.id;
    const isBlocked = window.isMessageUserBlocked(targetId);
    const unavailable = !targetId;

    if (blockConversationUserButton) {
        blockConversationUserButton.disabled = unavailable;
        blockConversationUserButton.textContent = isBlocked ? "Unblock" : "Block";
    }
    if (reportConversationUserButton) {
        reportConversationUserButton.disabled = unavailable || isBlocked;
    }
}

function openMessageReport(userId, username, messageId = null) {
    if (!userId) return;
    pendingMessageReport = {
        userId: String(userId),
        username: username || "this user",
        messageId: messageId ? String(messageId) : null
    };
    messageReportSubtitle.textContent =
        `Tell us why you are reporting ${pendingMessageReport.username}.`;
    messageReportReason.value = "";
    messageReportError.textContent = "";
    messageReportOverlay.hidden = false;
    messageReportReason.focus();
}

function closeMessageReport() {
    if (!messageReportOverlay) return;
    messageReportOverlay.hidden = true;
    messageReportForm?.reset();
    messageReportError.textContent = "";
    pendingMessageReport = null;
}

function reportMessageUser(userId, username, messageId = null) {
    openMessageReport(userId, username, messageId);
}

async function blockOrUnblockUser(userId, username) {
    if (!userId) return;
    const currentlyBlocked = window.isMessageUserBlocked(userId);
    if (!currentlyBlocked &&
        !window.confirm(`Block ${username || "this user"}? You will no longer be able to text each other.`)) {
        return;
    }

    const functionName = currentlyBlocked ? "unblock_user" : "block_user";
    let error;
    try {
        ({ error } = await supabaseClient.rpc(functionName, {
            target_user_id: String(userId)
        }));
    } catch (requestError) {
        console.error(`Could not ${currentlyBlocked ? "unblock" : "block"} user:`, requestError);
        alert(`Could not ${currentlyBlocked ? "unblock" : "block"} this user. Try again.`);
        return;
    }
    if (error) {
        console.error(`Could not ${currentlyBlocked ? "unblock" : "block"} user:`, error);
        alert(`Could not ${currentlyBlocked ? "unblock" : "block"} this user. Try again.`);
        return;
    }

    if (currentlyBlocked) {
        blockedUserIds.delete(String(userId));
        blockedUserRecords = blockedUserRecords.filter(
            record => String(record.blocked_user_id) !== String(userId)
        );
    } else {
        blockedUserIds.add(String(userId));
        blockedUserRecords.unshift({
            blocked_user_id: String(userId),
            username: username || "Player",
            blocked_at: new Date().toISOString()
        });
    }
    renderBlockedUsers();
    window.dispatchEvent(new Event("gamehub:blocked-users-refresh"));
    await refreshBlockedUsers();
    if (currentPrivateUser?.id === userId && !currentlyBlocked) {
        currentPrivateUser = null;
        privateChatUsername.textContent = "Select a conversation";
        privateMessages.innerHTML = `
            <div class="private-empty">
                <div class="private-empty-icon">🚫</div>
                <h3>Conversation blocked</h3>
                <p>Unblock this user to view or send messages.</p>
            </div>
        `;
        privateMessageInput.disabled = true;
        privateMessageSend.disabled = true;
        privateChatStatus.textContent = "You blocked this user.";
        setPrivateChatSafetyActions();
    } else if (currentPrivateUser?.id === userId && currentlyBlocked) {
        await openPrivateConversation(userId, username);
    }
    await loadConversations();
}

function renderBlockedUsers() {
    if (!blockedUsersList) return;
    blockedUsersList.replaceChildren();

    if (!blockedUserRecords.length) {
        const empty = document.createElement("div");
        empty.className = "messages-loading";
        empty.textContent = "You have not blocked anyone.";
        blockedUsersList.appendChild(empty);
    } else {
        blockedUserRecords.forEach(record => {
            const row = document.createElement("div");
            row.className = "blocked-user-item";

            const name = document.createElement("span");
            name.className = "blocked-user-name";
            name.textContent = record.username || "Player";

            const actions = document.createElement("div");
            actions.className = "blocked-user-actions";

            const unblock = document.createElement("button");
            unblock.type = "button";
            unblock.textContent = "Unblock";
            unblock.addEventListener("click", () =>
                blockOrUnblockUser(record.blocked_user_id, record.username)
            );

            const report = document.createElement("button");
            report.type = "button";
            report.textContent = "Report";
            report.addEventListener("click", () =>
                reportMessageUser(record.blocked_user_id, record.username)
            );

            actions.append(unblock, report);
            row.append(name, actions);
            blockedUsersList.appendChild(row);
        });
    }

    if (showBlockedUsersButton) {
        showBlockedUsersButton.textContent = blockedUserRecords.length
            ? `Blocked users (${blockedUserRecords.length})`
            : "Blocked users";
    }
}

async function findUserByUsername(username) {
    const { data, error } = await supabaseClient.rpc("find_user_by_username", {
        search_username: username
    });

    if (error) {
        console.error("User search error:", error);
        return null;
    }

    return data?.[0] || null;
}

function isMessagesOpen() {
    return messagesOverlay?.classList.contains("open");
}

function isWindowFocused() {
    return document.visibilityState === "visible" && document.hasFocus();
}

function getMessagePreview(value) {
    if (!value) return "";
    if (value.startsWith(GIF_PREFIX)) return "GIF";
    return value.replace(/\s+/g, " ").trim();
}

function getAvatarLetter(username) {
    return (username || "?").trim().charAt(0).toUpperCase() || "?";
}

function formatMessageTime(timestamp) {
    const date = new Date(timestamp);
    const now = new Date();
    const sameDay = date.toDateString() === now.toDateString();

    if (sameDay) {
        return date.toLocaleTimeString([], {
            hour: "numeric",
            minute: "2-digit"
        });
    }

    return date.toLocaleDateString([], {
        month: "short",
        day: "numeric"
    }) + " " + date.toLocaleTimeString([], {
        hour: "numeric",
        minute: "2-digit"
    });
}

function escapePrivateHTML(text) {
    const div = document.createElement("div");
    div.textContent = text ?? "";
    return div.innerHTML;
}

function createNotificationSound() {
    try {
        audioContext ||= new (window.AudioContext || window.webkitAudioContext)();

        if (audioContext.state === "suspended") {
            audioContext.resume();
        }

        const oscillator = audioContext.createOscillator();
        const gain = audioContext.createGain();

        oscillator.type = "sine";
        oscillator.frequency.setValueAtTime(660, audioContext.currentTime);
        oscillator.frequency.exponentialRampToValueAtTime(
            880,
            audioContext.currentTime + 0.09
        );

        gain.gain.setValueAtTime(0.0001, audioContext.currentTime);
        gain.gain.exponentialRampToValueAtTime(
            0.08,
            audioContext.currentTime + 0.015
        );
        gain.gain.exponentialRampToValueAtTime(
            0.0001,
            audioContext.currentTime + 0.16
        );

        oscillator.connect(gain);
        gain.connect(audioContext.destination);

        oscillator.start();
        oscillator.stop(audioContext.currentTime + 0.17);
    } catch (_) {}
}

function updateNotificationButton() {
    if (!enableMessageNotifications) return;

    if (!("Notification" in window)) {
        enableMessageNotifications.hidden = true;
        return;
    }

    if (Notification.permission === "granted" && areBrowserMessageNotificationsEnabled()) {
        enableMessageNotifications.textContent = "✓ Browser Notifications On";
        enableMessageNotifications.classList.add("enabled");
        enableMessageNotifications.setAttribute("aria-pressed", "true");
        enableMessageNotifications.title = "Click to turn browser notifications off.";
    } else if (Notification.permission === "denied") {
        enableMessageNotifications.textContent = "Browser Notifications Blocked";
        enableMessageNotifications.classList.remove("enabled");
        enableMessageNotifications.setAttribute("aria-pressed", "false");
        enableMessageNotifications.title =
            "Allow notifications for this site in your browser settings.";
    } else if (Notification.permission === "granted") {
        enableMessageNotifications.textContent = "🔕 Browser Notifications Off";
        enableMessageNotifications.classList.remove("enabled");
        enableMessageNotifications.setAttribute("aria-pressed", "false");
        enableMessageNotifications.title = "Click to turn browser notifications on.";
    } else {
        enableMessageNotifications.textContent = "🔔 Enable Browser Notifications";
        enableMessageNotifications.classList.remove("enabled");
        enableMessageNotifications.setAttribute("aria-pressed", "false");
        enableMessageNotifications.title =
            "Allow browser notifications for incoming texts.";
    }
}

function areBrowserMessageNotificationsEnabled() {
    try {
        return localStorage.getItem("gameHubBrowserMessageNotifications") !== "false";
    } catch (error) {
        console.error("Could not read the browser notification setting:", error);
        return false;
    }
}

async function toggleMessageNotifications() {
    if (!("Notification" in window)) return;

    if (Notification.permission === "granted") {
        const enabled = !areBrowserMessageNotificationsEnabled();
        try {
            localStorage.setItem(
                "gameHubBrowserMessageNotifications",
                String(enabled)
            );
        } catch (error) {
            console.error("Could not save the browser notification setting:", error);
            return;
        }

        updateNotificationButton();
        return;
    }

    if (Notification.permission === "denied") {
        updateNotificationButton();
        return;
    }

    try {
        const permission = await Notification.requestPermission();

        if (permission === "granted") {
            localStorage.setItem("gameHubBrowserMessageNotifications", "true");
        }
        updateNotificationButton();

    } catch (error) {
        console.error("Notification permission error:", error);
    }
}

function getMessageNotificationContainer() {
    let container = document.getElementById(
        "messageNotificationContainer"
    );

    if (!container) return null;

    if (!container.querySelector(".message-notification-toggle")) {
        const toggle = document.createElement("button");
        toggle.type = "button";
        toggle.className = "message-notification-toggle";
        toggle.setAttribute("aria-expanded", "false");
        toggle.setAttribute("aria-controls", "messageNotificationList");
        toggle.textContent = "🔔 Messages";

        const count = document.createElement("span");
        count.className = "message-notification-count";
        count.setAttribute("aria-label", "Unread message notifications");
        toggle.appendChild(count);

        const list = document.createElement("div");
        list.id = "messageNotificationList";
        list.className = "message-notification-list";
        list.hidden = true;
        list.setAttribute("aria-live", "polite");

        toggle.addEventListener("click", () => {
            messageNotificationMenuOpen = !messageNotificationMenuOpen;
            toggle.setAttribute(
                "aria-expanded",
                String(messageNotificationMenuOpen)
            );
            list.hidden = !messageNotificationMenuOpen;
        });

        container.append(toggle, list);
    }

    return container;
}

function renderMessageNotifications() {
    const container = getMessageNotificationContainer();
    if (!container) return;

    if (messageNotifications.length === 0) {
        messageNotificationMenuOpen = false;
        container.hidden = true;
    } else {
        container.hidden = false;
    }

    const toggle = container.querySelector(".message-notification-toggle");
    const count = toggle.querySelector(".message-notification-count");
    const list = container.querySelector(".message-notification-list");

    count.textContent = String(messageNotifications.length);
    count.hidden = messageNotifications.length === 0;
    list.replaceChildren();
    messageNotifications.forEach(notification => {
        list.appendChild(notification.element);
    });

    list.hidden = !messageNotificationMenuOpen;
    toggle.setAttribute(
        "aria-expanded",
        String(messageNotificationMenuOpen)
    );
}

function showMessageToast(
    username,
    message,
    messageId,
    allowOpen = true,
    senderId = ""
) {
    if (
        !allowOpen ||
        !messageId ||
        window.isMessageUserBlocked(senderId) ||
        !areInGameMessageNotificationsEnabled() ||
        messageNotifications.some(
            notification => String(notification.id) === String(messageId)
        )
    ) {
        return;
    }

    const container = getMessageNotificationContainer();
    if (!container) return;

    const toast = document.createElement("div");
    toast.className = "message-notification";

    if (messageId) {
        toast.dataset.messageId = messageId;
    }

    const avatar = document.createElement("div");
    avatar.className = "message-notification-avatar";
    avatar.textContent = getAvatarLetter(username);

    const content = document.createElement("div");
    content.className = "message-notification-content";

    const name = document.createElement("strong");
    name.textContent = username || "New message";

    const preview = document.createElement("span");
    preview.textContent = getMessagePreview(message);

    content.append(name, preview);

    const actions = document.createElement("div");
    actions.className = "message-notification-actions";

    if (allowOpen) {
        const openButton = document.createElement("button");

        openButton.type = "button";
        openButton.className = "message-notification-open";
        openButton.textContent = "Open";

        openButton.addEventListener("click", async () => {
            if (messagesOverlay) {
                messagesOverlay.classList.add("open");
            }

            await loadConversations();

            const conversation = conversationData.find(
                item => item.userId === senderId
            );

            if (conversation) {
                await openPrivateConversation(
                    conversation.userId,
                    conversation.username
                );
            }
        });

        actions.appendChild(openButton);
    }

    toast.append(avatar, content, actions);
    messageNotifications.unshift({
        id: messageId,
        senderId,
        element: toast
    });

    renderMessageNotifications();
}

function areInGameMessageNotificationsEnabled() {
    try {
        return localStorage.getItem(inGameMessagePopupPreferenceKey) === "true";
    } catch (error) {
        console.error("Could not read the in-game message setting:", error);
        return false;
    }
}

function syncMessageNotifications(unreadMessages, currentUserId) {
    unreadMessageRecords = (unreadMessages || []).filter(message =>
        message.recipient_id === currentUserId &&
        !message.read_at &&
        !window.isMessageUserBlocked(message.sender_id)
    );

    if (!areInGameMessageNotificationsEnabled()) {
        messageNotifications = [];
        renderMessageNotifications();
        return;
    }

    const unreadIds = new Set(
        unreadMessageRecords.map(message => String(message.id))
    );
    messageNotifications = messageNotifications.filter(notification =>
        unreadIds.has(String(notification.id))
    );

    unreadMessageRecords.forEach(message => {
        const existing = messageNotifications.some(
            notification => String(notification.id) === String(message.id)
        );
        if (existing) return;

        const conversation = conversationData.find(
            item => item.userId === message.sender_id
        );
        showMessageToast(
            conversation?.username || "New message",
            message.message || "",
            message.id,
            true,
            message.sender_id
        );
    });

    renderMessageNotifications();
}

function showBrowserMessageNotification(username, message) {
    if (
        !("Notification" in window) ||
        Notification.permission !== "granted" ||
        !areBrowserMessageNotificationsEnabled() ||
        document.visibilityState === "visible"
    ) {
        return;
    }

    try {
        const notification = new Notification(
            `New message from ${username}`,
            {
                body: getMessagePreview(message),
                tag: "gamehub-private-message",
                renotify: true
            }
        );

        notification.onclick = () => {
            window.focus();

            if (messagesOverlay) {
                messagesOverlay.classList.add("open");
            }

            notification.close();
        };
    } catch (error) {
        console.error("Could not show the browser message notification:", error);
    }
}

function scrollPrivateMessages() {
    if (privateMessages) {
        privateMessages.scrollTop = privateMessages.scrollHeight;
    }
}

function isGifMessage(value) {
    return typeof value === "string" &&
        value.startsWith(GIF_PREFIX);
}

function getGifUrl(value) {
    return value.slice(GIF_PREFIX.length).trim();
}

function isSafeGifUrl(url) {
    try {
        const parsed = new URL(url);

        if (parsed.protocol !== "https:") {
            return false;
        }

        return [
            "media.giphy.com",
            "i.giphy.com",
            "media.tenor.com",
            "c.tenor.com"
        ].includes(parsed.hostname);
    } catch (_) {
        return false;
    }
}

function appendMessageContent(container, messageText) {
    if (
        isGifMessage(messageText) &&
        isSafeGifUrl(getGifUrl(messageText))
    ) {
        const img = document.createElement("img");

        img.className = "private-message-gif";
        img.src = getGifUrl(messageText);
        img.alt = "GIF";
        img.loading = "lazy";
        img.referrerPolicy = "no-referrer";

        img.addEventListener("error", () => {
            img.replaceWith(
                document.createTextNode("GIF could not be loaded.")
            );
        });

        container.appendChild(img);
        return;
    }

    const text = document.createElement("div");

    text.className = "private-message-text";
    text.textContent = messageText || "";

    container.appendChild(text);
}

function addPrivateMessage(message, currentUserId) {
    if (!message?.id || !privateMessages) {
        return false;
    }

    const messageId = String(message.id);

    if (
        privateMessages.querySelector(
            `[data-message-id="${CSS.escape(messageId)}"]`
        )
    ) {
        return false;
    }

    const empty = privateMessages.querySelector(
        ".private-empty"
    );

    if (empty) {
        empty.remove();
    }

    const wrapper = document.createElement("div");

    wrapper.className = "private-message";
    wrapper.dataset.messageId = messageId;

    const mine = message.sender_id === currentUserId;

    if (mine) {
        wrapper.classList.add("mine");
    }

    const bubble = document.createElement("div");
    bubble.className = "private-message-bubble";

    appendMessageContent(
        bubble,
        message.message || ""
    );

    const meta = document.createElement("div");
    meta.className = "private-message-meta";

    const time = document.createElement("span");
    time.className = "private-message-time";
    time.textContent = formatMessageTime(
        message.created_at
    );

    meta.appendChild(time);
    bubble.appendChild(meta);
    wrapper.appendChild(bubble);

    if (!mine && message.sender_id) {
        const actions = document.createElement("div");
        actions.className = "private-message-safety-actions";

        const report = document.createElement("button");
        report.type = "button";
        report.textContent = "Report";
        report.addEventListener("click", () =>
            reportMessageUser(
                message.sender_id,
                currentPrivateUser?.username,
                message.id
            )
        );

        const block = document.createElement("button");
        block.type = "button";
        block.textContent = "Block";
        block.addEventListener("click", () =>
            blockOrUnblockUser(
                message.sender_id,
                currentPrivateUser?.username
            )
        );

        actions.append(report, block);
        wrapper.appendChild(actions);
    }

    privateMessages.appendChild(wrapper);

    return true;
}

async function loadPrivateMessages(
    currentUserId,
    otherUserId
) {
    if (!privateMessages) return;

    if (window.isMessageUserBlocked(otherUserId)) {
        privateMessages.innerHTML = `
            <div class="private-empty">
                <div class="private-empty-icon">🚫</div>
                <h3>Conversation blocked</h3>
                <p>Unblock this user to view or send messages.</p>
            </div>
        `;
        return;
    }

    privateMessages.innerHTML =
        `<div class="messages-loading">Loading messages...</div>`;

    const { data, error } = await supabaseClient
        .from("private_messages")
        .select("*")
        .or(
            `and(sender_id.eq.${currentUserId},recipient_id.eq.${otherUserId}),and(sender_id.eq.${otherUserId},recipient_id.eq.${currentUserId})`
        )
        .order("created_at", {
            ascending: true
        });

    if (error) {
        console.error(
            "Could not load private messages:",
            error
        );

        privateMessages.innerHTML =
            `<div class="messages-loading">Could not load messages.</div>`;

        return;
    }

    privateMessages.innerHTML = "";

    if (!data?.length) {
        privateMessages.innerHTML = `
            <div class="private-empty">
                <div class="private-empty-icon">💬</div>
                <h3>No messages yet</h3>
                <p>Send the first message.</p>
            </div>
        `;

        return;
    }

    data.forEach(message => {
        addPrivateMessage(message, currentUserId);
    });

    scrollPrivateMessages();
}

async function loadConversationUser(
    userId,
    conversation
) {
    try {
        const username = await window.getUsernameById(
            userId,
            conversation.username
        );

        if (!username) {
            conversation.username = "Unknown User";
            return conversation;
        }

        conversation.username = username;
        return conversation;
    } catch (error) {
        console.error(
            "Could not load username:",
            error
        );

        return null;
    }
}

function renderConversations(filter = "") {
    if (!conversationList) return;

    const search = filter
        .trim()
        .toLowerCase();

    const filtered = conversationData.filter(
        item =>
            !search ||
            item.username
                .toLowerCase()
                .includes(search) ||
            getMessagePreview(
                item.latest?.message
            )
                .toLowerCase()
                .includes(search)
    );

    conversationList.innerHTML = "";

    if (!filtered.length) {
        conversationList.innerHTML =
            `<div class="messages-loading">${
                conversationData.length
                    ? "No conversations match your search."
                    : "No conversations yet."
            }</div>`;

        return;
    }

    filtered.forEach(conversation => {
        if (window.isMessageUserBlocked(conversation.userId)) return;

        const item = document.createElement("button");

        item.type = "button";
        item.className = "conversation-item";
        item.dataset.userId = conversation.userId;

        if (
            currentPrivateUser?.id ===
            conversation.userId
        ) {
            item.classList.add("active");
        }

        const avatar = document.createElement("span");

        avatar.className = "conversation-avatar";
        avatar.textContent =
            getAvatarLetter(
                conversation.username
            );

        const body = document.createElement("span");
        body.className = "conversation-main";

        const top = document.createElement("span");
        top.className = "conversation-top";

        const name = document.createElement("strong");
        setRankedUsername(
            name,
            conversation.username,
            conversation.userId
        );

        const time = document.createElement("time");
        time.textContent =
            formatMessageTime(
                conversation.latest.created_at
            );

        top.append(name, time);

        const preview = document.createElement("span");
        preview.className =
            "conversation-preview";

        preview.textContent =
            getMessagePreview(
                conversation.latest.message
            );

        body.append(top, preview);
        item.append(avatar, body);

        if (conversation.unread > 0) {
            const unread =
                document.createElement("span");

            unread.className =
                "conversation-unread";

            unread.textContent =
                conversation.unread > 99
                    ? "99+"
                    : conversation.unread;

            item.appendChild(unread);
        }

        item.addEventListener(
            "click",
            () =>
                openPrivateConversation(
                    conversation.userId,
                    conversation.username
                )
        );

        conversationList.appendChild(item);
    });
}

async function loadConversations() {
    const requestId = ++conversationLoadSequence;
    const user = await getCurrentUser();

    if (requestId !== conversationLoadSequence) return;

    if (!safeUser(user) || !conversationList) {
        conversationData = [];
        syncMessageNotifications([], user?.id);
        updateUnreadCount();
        return;
    }

    if (!await refreshBlockedUsers()) {
        if (requestId === conversationLoadSequence) {
            conversationList.innerHTML =
                `<div class="messages-loading">Could not verify blocked users. Try again.</div>`;
        }
        return;
    }
    if (requestId !== conversationLoadSequence) return;

    conversationList.innerHTML =
        `<div class="messages-loading">Loading conversations...</div>`;

    const { data, error } =
        await supabaseClient
            .from("private_messages")
            .select("*")
            .or(
                `sender_id.eq.${user.id},recipient_id.eq.${user.id}`
            )
            .order("created_at", {
                ascending: false
            });

    if (error) {
        if (requestId !== conversationLoadSequence) return;

        console.error(
            "Could not load conversations:",
            error
        );

        conversationData = [];
        syncMessageNotifications([], user.id);

        conversationList.innerHTML =
            `<div class="messages-loading">Could not load messages.</div>`;

        return;
    }

    if (requestId !== conversationLoadSequence) return;

    const existingUsernames = new Map(
        conversationData.map(conversation => [
            conversation.userId,
            conversation.username
        ])
    );
    const map = new Map();

    (data || []).forEach(message => {
        const otherUserId =
            message.sender_id === user.id
                ? message.recipient_id
                : message.sender_id;

        if (window.isMessageUserBlocked(otherUserId)) return;

        if (!map.has(otherUserId)) {
            map.set(otherUserId, {
                userId: otherUserId,
                latest: message,
                unread: 0,
                username:
                    existingUsernames.get(otherUserId) ||
                    "Unknown User"
            });
        }

        if (
            message.recipient_id === user.id &&
            !message.read_at
        ) {
            map.get(otherUserId).unread++;
        }
    });

    const nextConversationData =
        Array.from(map.values());

    await Promise.all(
        nextConversationData.map(
            conversation =>
                loadConversationUser(
                    conversation.userId,
                    conversation
                )
        )
    );

    if (requestId !== conversationLoadSequence) return;

    conversationData = nextConversationData;

    syncMessageNotifications(data || [], user.id);

    conversationData.sort(
        (a, b) =>
            new Date(
                b.latest.created_at
            ) -
            new Date(
                a.latest.created_at
            )
    );

    renderConversations(
        messageUserSearch?.value || ""
    );

    updateUnreadCount();
}

async function openPrivateConversation(
    userId,
    username
) {
    const user = await getCurrentUser();

    if (!safeUser(user)) return;
    if (!await refreshBlockedUsers()) {
        if (privateChatStatus) {
            privateChatStatus.textContent =
                "Could not verify block status. Please try again.";
        }
        if (privateMessageInput) privateMessageInput.disabled = true;
        if (privateMessageSend) privateMessageSend.disabled = true;
        return;
    }

    currentPrivateUser = {
        id: userId,
        username
    };

    if (privateChatUsername) {
        privateChatUsername.textContent =
            username;
    }

    if (privateChatStatus) {
        privateChatStatus.textContent = window.isMessageUserBlocked(userId)
            ? "You blocked this user."
            : "Private conversation";
    }

    const isBlocked = window.isMessageUserBlocked(userId);
    if (privateMessageInput) {
        privateMessageInput.disabled = isBlocked;
        if (!isBlocked) privateMessageInput.focus();
    }
    if (privateMessageSend) privateMessageSend.disabled = isBlocked;
    setPrivateChatSafetyActions();

    await loadPrivateMessages(
        user.id,
        userId
    );

    if (isBlocked) return;

    await markMessagesRead(
        user.id,
        userId
    );

    await loadConversations();
    await updateUnreadCount();
}

async function markMessagesRead(
    currentUserId,
    otherUserId
) {
    const { error } = await supabaseClient.rpc(
        "mark_private_messages_read",
        { p_sender_id: otherUserId }
    );

    if (error) {
        console.error(
            "Could not mark messages read:",
            error
        );
        return;
    }

    const conversation = conversationData.find(
        item => item.userId === otherUserId
    );

    if (conversation) {
        conversation.unread = 0;
    }

    updateUnreadCount();
}

function updateUnreadCount() {
    if (!unreadMessagesBadge) return;

    const count = conversationData.reduce(
        (total, conversation) =>
            total + (Number(conversation.unread) || 0),
        0
    );

    if (count > 0) {
        unreadMessagesBadge.textContent = count > 99 ? "99+" : count;
        unreadMessagesBadge.setAttribute(
            "aria-label",
            `${count} unread ${count === 1 ? "text" : "texts"}`
        );

        unreadMessagesBadge.classList.add(
            "visible"
        );
    } else {
        unreadMessagesBadge.textContent = "0";
        unreadMessagesBadge.removeAttribute("aria-label");

        unreadMessagesBadge.classList.remove(
            "visible"
        );
    }
}

function sendTypingBroadcast() {
    if (
        !privateMessagesChannel ||
        !currentPrivateUser
    ) {
        return;
    }

    getCurrentUser().then(user => {
        if (!user) return;

        privateMessagesChannel.send({
            type: "broadcast",
            event: "typing",
            payload: {
                sender_id: user.id,
                recipient_id:
                    currentPrivateUser.id,
                username:
                    user.user_metadata?.username ||
                    "Someone",
                typing: true
            }
        }).catch(() => {});
    });
}

function setupTyping() {
    if (!privateMessageInput) return;

    privateMessageInput.addEventListener(
        "input",
        () => {
            if (
                !currentPrivateUser ||
                !privateMessageInput.value.trim()
            ) {
                return;
            }

            sendTypingBroadcast();

            isTyping = true;

            clearTimeout(typingTimeout);

            typingTimeout = setTimeout(() => {
                isTyping = false;
            }, 1200);
        }
    );
}

function setTypingStatus(
    username,
    visible
) {
    if (!privateChatStatus) return;

    if (
        visible &&
        currentPrivateUser?.username === username
    ) {
        privateChatStatus.textContent =
            `${username} is typing...`;
    } else if (currentPrivateUser) {
        privateChatStatus.textContent =
            "Private conversation";
    }
}

function setupPrivateMessageRealtime() {
    getCurrentUser().then(async user => {
        if (!safeUser(user)) return;

        if (privateMessagesChannel) {
            await supabaseClient.removeChannel(
                privateMessagesChannel
            );
        }

        privateMessagesChannel =
            supabaseClient
                .channel(
                    `private-messages-${user.id}`
                )
                .on(
                    "postgres_changes",
                    {
                        event: "INSERT",
                        schema: "public",
                        table: "private_messages"
                    },
                    async payload => {
                        const message =
                            payload.new;

                        if (
                            !message ||
                            (
                                message.sender_id !==
                                    user.id &&
                                message.recipient_id !==
                                    user.id
                            )
                        ) {
                            return;
                        }

                        const incoming =
                            message.recipient_id ===
                            user.id;
                        if (incoming && window.isMessageUserBlocked(message.sender_id)) {
                            return;
                        }

                        const isCurrentConversation =
                            currentPrivateUser &&
                            (
                                message.sender_id ===
                                    currentPrivateUser.id ||
                                message.recipient_id ===
                                    currentPrivateUser.id
                            );

                        if (isCurrentConversation) {
                            const added =
                                addPrivateMessage(
                                    message,
                                    user.id
                                );

                            if (added) {
                                scrollPrivateMessages();
                            }

                            if (
                                incoming &&
                                isMessagesOpen() &&
                                isWindowFocused()
                            ) {
                                await markMessagesRead(
                                    user.id,
                                    message.sender_id
                                );
                            }
                        }

                        await loadConversations();
                        await updateUnreadCount();

                        if (incoming) {
                            const shouldToast =
                                !isMessagesOpen() ||
                                !isWindowFocused() ||
                                !isCurrentConversation;

                            const senderConversation =
                                conversationData.find(
                                    item =>
                                        item.userId ===
                                        message.sender_id
                                );

                            const senderName =
                                senderConversation?.username ||
                                "New message";

                            if (shouldToast) {
                                showMessageToast(
                                    senderName,
                                    message.message,
                                    message.id,
                                    true,
                                    message.sender_id
                                );

                                showBrowserMessageNotification(
                                    senderName,
                                    message.message
                                );
                            } else {
                                createNotificationSound();
                            }
                        }
                    }
                )
                .on(
                    "postgres_changes",
                    {
                        event: "UPDATE",
                        schema: "public",
                        table: "private_messages"
                    },
                    async payload => {
                        const message =
                            payload.new;

                        if (
                            !message ||
                            (
                                message.sender_id !==
                                    user.id &&
                                message.recipient_id !==
                                    user.id
                            )
                        ) {
                            return;
                        }

                        await loadConversations();
                        await updateUnreadCount();
                    }
                )
                .on(
                    "broadcast",
                    {
                        event: "typing"
                    },
                    payload => {
                        const data =
                            payload.payload || {};

                        if (
                            !currentPrivateUser ||
                            data.recipient_id !==
                                user.id
                        ) {
                            return;
                        }

                        if (
                            data.sender_id !==
                            currentPrivateUser.id
                        ) {
                            return;
                        }

                        setTypingStatus(
                            data.username,
                            Boolean(data.typing)
                        );

                        clearTimeout(
                            typingTimeout
                        );

                        typingTimeout =
                            setTimeout(() => {
                                setTypingStatus(
                                    data.username,
                                    false
                                );
                            }, 1400);
                    }
                )
                .subscribe(status => {
                    console.log(
                        "Private messages realtime:",
                        status
                    );
                });
    });
}

async function sendPrivateMessage(
    messageValue
) {
    const message =
        messageValue.trim();

    if (!message) return;

    const user =
        await getCurrentUser();

    if (
        !safeUser(user) ||
        !currentPrivateUser
    ) {
        return;
    }

    if (window.isMessageUserBlocked(currentPrivateUser.id)) {
        alert("Unblock this user before sending a message.");
        return;
    }

    privateMessageSend.disabled = true;

    const { error } =
        await supabaseClient
            .from("private_messages")
            .insert({
                sender_id: user.id,
                recipient_id:
                    currentPrivateUser.id,
                message
            });

    if (error) {
        console.error(
            "Could not send private message:",
            error
        );

        alert("Could not send your message.");
    } else {
        privateMessageInput.value = "";
    }

    privateMessageSend.disabled = false;
    privateMessageInput.focus();
}

function insertAtCursor(
    input,
    value
) {
    const start =
        input.selectionStart ??
        input.value.length;

    const end =
        input.selectionEnd ??
        input.value.length;

    input.value =
        input.value.slice(0, start) +
        value +
        input.value.slice(end);

    const cursor =
        start + value.length;

    input.focus();

    input.setSelectionRange(
        cursor,
        cursor
    );
}

function setupEmojiPicker() {
    if (
        !privateMessageForm ||
        !privateMessageInput ||
        privateMessageForm.querySelector(
            ".emoji-picker-container"
        )
    ) {
        return;
    }

    const container =
        document.createElement("div");

    container.className =
        "emoji-picker-container";

    const button =
        document.createElement("button");

    button.type = "button";
    button.className =
        "message-tool-button emoji-picker-toggle";
    button.textContent = "😊";
    button.title = "Emoji";
    button.setAttribute(
        "aria-label",
        "Open emoji picker"
    );
    button.setAttribute(
        "aria-expanded",
        "false"
    );

    const panel =
        document.createElement("div");

    panel.className =
        "emoji-picker-panel";

    panel.hidden = true;

    const top =
        document.createElement("div");

    top.className =
        "emoji-picker-header";

    top.innerHTML =
        `<strong>Emoji</strong>`;

    const close =
        document.createElement("button");

    close.type = "button";
    close.className =
        "picker-close-button";
    close.textContent = "×";

    top.appendChild(close);

    const search =
        document.createElement("input");

    search.className =
        "emoji-search";

    search.type = "search";
    search.placeholder =
        "Search emojis...";
    search.autocomplete = "off";

    const categories =
        document.createElement("div");

    categories.className =
        "emoji-categories";

    const grid =
        document.createElement("div");

    grid.className =
        "emoji-grid";

    let activeCategory =
        Object.keys(emojiCategories)[0];

    function renderEmojis(list) {
        grid.innerHTML = "";

        list.forEach(emoji => {
            const emojiButton =
                document.createElement("button");

            emojiButton.type = "button";
            emojiButton.className =
                "emoji-choice";
            emojiButton.textContent =
                emoji;
            emojiButton.title = emoji;

            emojiButton.addEventListener(
                "click",
                () =>
                    insertAtCursor(
                        privateMessageInput,
                        emoji
                    )
            );

            grid.appendChild(
                emojiButton
            );
        });
    }

    Object.keys(
        emojiCategories
    ).forEach(category => {
        const categoryButton =
            document.createElement("button");

        categoryButton.type = "button";
        categoryButton.className =
            "emoji-category";

        categoryButton.textContent =
            category;

        categoryButton.addEventListener(
            "click",
            () => {
                activeCategory =
                    category;

                search.value = "";

                categories
                    .querySelectorAll("button")
                    .forEach(item =>
                        item.classList.remove(
                            "active"
                        )
                    );

                categoryButton.classList.add(
                    "active"
                );

                renderEmojis(
                    emojiCategories[
                        category
                    ]
                );
            }
        );

        categories.appendChild(
            categoryButton
        );
    });

    categories.firstElementChild?.classList.add(
        "active"
    );

    search.addEventListener(
        "input",
        () => {
            const query =
                search.value
                    .trim()
                    .toLowerCase();

            if (!query) {
                renderEmojis(
                    emojiCategories[
                        activeCategory
                    ]
                );

                return;
            }

            renderEmojis(
                Object.values(
                    emojiCategories
                )
                    .flat()
                    .filter(
                        emoji =>
                            emoji.includes(
                                query
                            )
                    )
            );
        }
    );

    function closePicker() {
        panel.hidden = true;

        button.setAttribute(
            "aria-expanded",
            "false"
        );
    }

    button.addEventListener(
        "click",
        event => {
            event.stopPropagation();

            const open =
                !panel.hidden;

            closeAllPickers();

            panel.hidden = open;

            button.setAttribute(
                "aria-expanded",
                String(!open)
            );
        }
    );

    close.addEventListener(
        "click",
        closePicker
    );

    panel.addEventListener(
        "click",
        event =>
            event.stopPropagation()
    );

    panel.append(
        top,
        search,
        categories,
        grid
    );

    container.append(
        button,
        panel
    );

    privateMessageForm.insertBefore(
        container,
        privateMessageInput
    );

    renderEmojis(
        emojiCategories[
            activeCategory
        ]
    );
}

function setupGifPicker() {
    if (
        !privateMessageForm ||
        !privateMessageInput ||
        privateMessageForm.querySelector(
            ".gif-picker-container"
        )
    ) {
        return;
    }

    const container =
        document.createElement("div");

    container.className =
        "gif-picker-container";

    const button =
        document.createElement("button");

    button.type = "button";
    button.className =
        "message-tool-button gif-picker-toggle";
    button.textContent = "GIF";
    button.title = "GIFs";

    button.setAttribute(
        "aria-label",
        "Open GIF picker"
    );

    button.setAttribute(
        "aria-expanded",
        "false"
    );

    const panel =
        document.createElement("div");

    panel.className =
        "gif-picker-panel";

    panel.hidden = true;

    const top =
        document.createElement("div");

    top.className =
        "gif-picker-header";

    top.innerHTML =
        `<strong>GIFs</strong><span>Pick a reaction</span>`;

    const grid =
        document.createElement("div");

    grid.className =
        "gif-grid";

    gifOptions.forEach(gif => {
        const choice =
            document.createElement("button");

        choice.type = "button";
        choice.className =
            "gif-choice";
        choice.title =
            gif.name;

        const img =
            document.createElement("img");

        img.src = gif.url;
        img.alt = gif.name;
        img.loading = "lazy";
        img.referrerPolicy =
            "no-referrer";

        const label =
            document.createElement("span");

        label.textContent =
            gif.name;

        choice.append(
            img,
            label
        );

        choice.addEventListener(
            "click",
            () => {
                panel.hidden = true;

                button.setAttribute(
                    "aria-expanded",
                    "false"
                );

                sendPrivateMessage(
                    GIF_PREFIX +
                    gif.url
                );
            }
        );

        grid.appendChild(
            choice
        );
    });

    const urlRow =
        document.createElement("div");

    urlRow.className =
        "gif-url-row";

    const urlInput =
        document.createElement("input");

    urlInput.type = "url";
    urlInput.placeholder =
        "Paste a Giphy/Tenor GIF URL...";

    const urlSend =
        document.createElement("button");

    urlSend.type = "button";
    urlSend.textContent =
        "Send";

    urlSend.addEventListener(
        "click",
        () => {
            const url =
                urlInput.value.trim();

            if (!isSafeGifUrl(url)) {
                urlInput.setCustomValidity(
                    "Use a Giphy or Tenor GIF URL."
                );

                urlInput.reportValidity();

                return;
            }

            urlInput.setCustomValidity("");
            urlInput.value = "";

            panel.hidden = true;

            button.setAttribute(
                "aria-expanded",
                "false"
            );

            sendPrivateMessage(
                GIF_PREFIX + url
            );
        }
    );

    urlRow.append(
        urlInput,
        urlSend
    );

    panel.append(
        top,
        grid,
        urlRow
    );

    container.append(
        button,
        panel
    );

    privateMessageForm.insertBefore(
        container,
        privateMessageInput
    );

    button.addEventListener(
        "click",
        event => {
            event.stopPropagation();

            const open =
                !panel.hidden;

            closeAllPickers();

            panel.hidden = open;

            button.setAttribute(
                "aria-expanded",
                String(!open)
            );
        }
    );

    panel.addEventListener(
        "click",
        event =>
            event.stopPropagation()
    );
}

function closeAllPickers() {
    document
        .querySelectorAll(
            ".emoji-picker-panel, .gif-picker-panel"
        )
        .forEach(panel => {
            panel.hidden = true;
        });

    document
        .querySelectorAll(
            ".emoji-picker-toggle, .gif-picker-toggle"
        )
        .forEach(button => {
            button.setAttribute(
                "aria-expanded",
                "false"
            );
        });
}

function setupMessageUI() {
    setupEmojiPicker();
    setupGifPicker();
    setupTyping();

    document.addEventListener(
        "click",
        event => {
            if (
                !event.target.closest(
                    ".emoji-picker-container, .gif-picker-container"
                )
            ) {
                closeAllPickers();
            }
        }
    );

    document.addEventListener(
        "keydown",
        event => {
            if (event.key === "Escape") {
                closeAllPickers();
            }
        }
    );

    if (messageUserSearch) {
        messageUserSearch.addEventListener(
            "input",
            () =>
                renderConversations(
                    messageUserSearch.value
                )
        );
    }

    if (enableMessageNotifications) {
        enableMessageNotifications.addEventListener(
            "click",
            toggleMessageNotifications
        );

        updateNotificationButton();
    }

}

window.addEventListener("gamehub:message-popup-preference", () => {
    if (areInGameMessageNotificationsEnabled()) {
        void loadConversations();
    } else {
        messageNotifications = [];
        renderMessageNotifications();
    }
});

window.addEventListener("storage", event => {
    if (event.key !== inGameMessagePopupPreferenceKey) return;

    if (areInGameMessageNotificationsEnabled()) {
        void loadConversations();
    } else {
        messageNotifications = [];
        renderMessageNotifications();
    }
});

window.addEventListener("storage", event => {
    if (event.key === "gameHubBrowserMessageNotifications") {
        updateNotificationButton();
    }
});

if (messagesButton) {
    messagesButton.addEventListener(
        "click",
        async () => {
            const user =
                await getCurrentUser();

            if (!safeUser(user)) {
                alert(
                    "Please log in to use messages."
                );

                if (
                    typeof loginOverlay !==
                        "undefined" &&
                    loginOverlay
                ) {
                    loginOverlay.classList.add(
                        "open"
                    );
                }

                return;
            }

            if (
                typeof accountMenu !==
                    "undefined" &&
                accountMenu
            ) {
                accountMenu.classList.remove(
                    "open"
                );
            }

            messagesOverlay?.classList.add(
                "open"
            );

            await loadConversations();
            await updateUnreadCount();

            privateMessageInput?.focus();
        }
    );
}

function closeMessagesOverlay() {
    messagesOverlay?.classList.remove("open");

    if (
        new URLSearchParams(window.location.search)
            .has("gameMessagesOverlay") &&
        window.parent !== window
    ) {
        window.parent.postMessage(
            "gamehub-close-message-overlay",
            window.location.origin
        );
    }
}

closeMessages?.addEventListener(
    "click",
    closeMessagesOverlay
);

messagesOverlay?.addEventListener(
    "click",
    event => {
        if (
            event.target ===
            messagesOverlay
        ) {
            closeMessagesOverlay();
        }
    }
);

privateMessageForm?.addEventListener(
    "submit",
    event => {
        event.preventDefault();

        sendPrivateMessage(
            privateMessageInput.value
        );
    }
);

privateMessageInput?.addEventListener(
    "keydown",
    event => {
        if (
            event.key === "Enter" &&
            !event.shiftKey
        ) {
            event.preventDefault();

            privateMessageForm?.requestSubmit();
        }
    }
);

showBlockedUsersButton?.addEventListener("click", async () => {
    const showBlocked = blockedUsersList.hidden;
    blockedUsersList.hidden = !showBlocked;
    conversationList.hidden = showBlocked;
    showBlockedUsersButton.setAttribute("aria-expanded", String(showBlocked));
    if (showBlocked) await refreshBlockedUsers();
});

blockConversationUserButton?.addEventListener("click", () => {
    if (!currentPrivateUser) return;
    void blockOrUnblockUser(
        currentPrivateUser.id,
        currentPrivateUser.username
    );
});

reportConversationUserButton?.addEventListener("click", () => {
    if (!currentPrivateUser) return;
    reportMessageUser(
        currentPrivateUser.id,
        currentPrivateUser.username
    );
});

messageReportForm?.addEventListener("submit", async event => {
    event.preventDefault();
    if (!pendingMessageReport) return;

    const reason = messageReportReason.value.trim();
    if (reason.length < 5 || reason.length > 1000) {
        messageReportError.textContent =
            "Enter a reason between 5 and 1000 characters.";
        return;
    }

    submitMessageReportButton.disabled = true;
    messageReportError.textContent = "";
    let error;
    try {
        ({ error } = await supabaseClient.rpc(
            "submit_private_message_report",
            {
                target_user_id: pendingMessageReport.userId,
                target_message_id: pendingMessageReport.messageId,
                report_reason: reason
            }
        ));
    } catch (requestError) {
        console.error("Could not submit private-message report:", requestError);
        submitMessageReportButton.disabled = false;
        messageReportError.textContent =
            "Could not submit this report. Please try again.";
        return;
    }
    submitMessageReportButton.disabled = false;

    if (error) {
        console.error("Could not submit private-message report:", error);
        messageReportError.textContent =
            "Could not submit this report. Please try again.";
        return;
    }

    closeMessageReport();
    alert("Thanks. Your report was sent to the site owner.");
});

document.getElementById("closeMessageReport")?.addEventListener(
    "click",
    closeMessageReport
);
document.getElementById("cancelMessageReport")?.addEventListener(
    "click",
    closeMessageReport
);
messageReportOverlay?.addEventListener("click", event => {
    if (event.target === messageReportOverlay) closeMessageReport();
});
document.addEventListener("keydown", event => {
    if (event.key === "Escape" && messageReportOverlay && !messageReportOverlay.hidden) {
        closeMessageReport();
    }
});

let messageRefreshPromise = null;

function refreshMessageState() {
    if (messageRefreshPromise) return messageRefreshPromise;

    messageRefreshPromise = (async () => {
        const user = await getCurrentUser();
        if (!safeUser(user)) return;

        if (currentPrivateUser && isMessagesOpen()) {
            await markMessagesRead(
                user.id,
                currentPrivateUser.id
            );
        }

        await loadConversations();
    })().finally(() => {
        messageRefreshPromise = null;
    });

    return messageRefreshPromise;
}

document.addEventListener("visibilitychange", () => {
    if (document.visibilityState === "visible") {
        refreshMessageState();
    }
});

window.addEventListener("focus", refreshMessageState);

setupMessageUI();

async function openMessagesFromGameNotification() {
    const params = new URLSearchParams(window.location.search);
    if (!params.has("gameMessagesOverlay") || !messagesOverlay) {
        return;
    }

    messagesOverlay.classList.add("open");

    const user = await getCurrentUser();
    if (!safeUser(user)) {
        if (privateChatStatus) {
            privateChatStatus.textContent = "Sign in to view your texts.";
        }
        return;
    }

    await loadConversations();
    await updateUnreadCount();

    const targetUserId = params.get("messageUserId");
    if (!targetUserId) {
        return;
    }

    let conversation = conversationData.find(
        item => item.userId === targetUserId
    );

    if (!conversation) {
        conversation = await loadConversationUser(targetUserId, {
            userId: targetUserId,
            username: "Unknown User"
        });
    }

    if (conversation) {
        await openPrivateConversation(
            conversation.userId,
            conversation.username
        );
    }
}

if (new URLSearchParams(window.location.search).has("gameMessagesOverlay")) {
    window.setTimeout(() => {
        void openMessagesFromGameNotification();
    }, 0);
}

supabaseClient.auth.onAuthStateChange((_event, session) => {
    const nextUserId = session?.user?.id || null;
    if (nextUserId === activeMessageUserId) return;

    activeMessageUserId = nextUserId;
    conversationData = [];

    window.setTimeout(async () => {
        if (!nextUserId) {
            conversationLoadSequence++;
            conversationData = [];
            currentPrivateUser = null;
            updateUnreadCount();

            if (privateMessagesChannel) {
                const channel = privateMessagesChannel;
                privateMessagesChannel = null;
                await supabaseClient.removeChannel(channel);
            }

            if (conversationList) {
                conversationList.innerHTML =
                    `<div class="messages-loading">Sign in to view your texts.</div>`;
            }

            return;
        }

        setupPrivateMessageRealtime();
        await loadConversations();
    }, 0);
});