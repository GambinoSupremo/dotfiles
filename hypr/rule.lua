local displays = require("displays")

-- Rule ordering matters in Hyprland.

-- Floating Ghostty helper terminal
hl.window_rule({
    name = "ghostty-floating",
    match = { class = "com.ghostty.floating" },
    float = true,
    size = { 900, 600 },
})

-- Satty screenshot editor (Super+Shift+S) floats centered
hl.window_rule({
    name = "satty-floating",
    match = { class = "^com\\.gabm\\.satty$" },
    float = true,
    center = true,
    size = "monitor_w*0.7 monitor_h*0.7",
})

-- Steam + games → workspace 2 (Alienware); "silent" = no workspace switch or focus steal.
-- no_follow_mouse: hovering them doesn't grab focus (and scroll the view back); click instead.
-- Anchored (^...$) to match niri/windowrules.kdl — unanchored "steam" also
-- substring-matches "steam_app_NNNNNN", which was letting steam-secondary-float
-- below force-float actual game windows.
-- Steam toggles its own maximize on start, which would knock a fullscreen game out.
-- The monitor line matters: the Philips "2" (ws 12) shares the name, and launching
-- from it would match the rule as "already there".
hl.window_rule({
    name = "steam-main",
    match = { class = "^steam$" },
    monitor = displays.main .. " silent",
    workspace = "2 silent",
    no_follow_mouse = true,
    suppress_event = "maximize",
})

-- Proton with PROTON_ENABLE_WAYLAND=1 names the window after the exe instead
-- (Deadlock is deadlock.exe), and native Linux games use their own class (dota2).
hl.window_rule({
    name = "steam-games",
    match = { class = "^(steam_app_.*|.*\\.exe|dota2|gamescope)$" },
    monitor = displays.main .. " silent",
    workspace = "2 silent",
    no_follow_mouse = true,
    tile = true, -- Wayland games can ask to float
    fullscreen = true,
    -- Their fullscreen requests name a monitor, which would pull them to whatever workspace it shows.
    suppress_event = "fullscreenoutput",
})

-- Wayland-mode games (Deadlock) un-fullscreen and maximize themselves right after
-- mapping, landing tiled under the bar. Ignore their requests; Super+F still toggles.
hl.window_rule({
    name = "wayland-games-keep-fullscreen",
    match = { class = "^.*\\.exe$" },
    suppress_event = "fullscreen maximize fullscreenoutput",
})

-- Hyprland holds the cursor inside a fullscreen game even when the game's own
-- lock slips (the Hyprland FAQ fix). Super+F, or Super+number /
-- Super+Ctrl+arrow to another monitor, lets go.
hl.window_rule({
    name = "steam-games-confine",
    match = { class = "^(steam_app_.*|.*\\.exe|dota2|gamescope)$", fullscreen = true },
    confine_pointer = true,
})

-- Pre-launch "Launcher" windows (updaters, EAC/BattlEye prompts, etc.) share
-- the steam_app_ class with the actual game, so the rule above was tiling
-- them too. Float them back to their own requested size (later rules win).
-- Confirmed via Marvel Rivals (class steam_app_2767030): title starts as
-- "broken" (Proton placeholder) then flips to "Launcher".
hl.window_rule({
    name = "steam-games-launcher-float",
    match = { class = "^(steam_app_.*|.*\\.exe|dota2|gamescope)$", title = "^(Launcher|broken)$" },
    float = true,
    fullscreen = false,
})

-- Battle.net (Lutris/umu: steam_app_default) isn't a game; WoW's own window still goes fullscreen.
hl.window_rule({
    name = "battlenet-float",
    match = { class = "^steam_app_default$", title = "^Battle\\.net" },
    float = true,
    fullscreen = false,
    -- It signs in at login; don't let that pull focus to ws 2.
    no_initial_focus = true,
    suppress_event = "activate activatefocus fullscreen maximize fullscreenoutput",
})

-- Keep the main Battle.net window out of sight; it runs on its own (no key to show it).
hl.window_rule({
    name = "battlenet-hide",
    match = { class = "^steam_app_default$", title = "^Battle\\.net$" },
    workspace = "special:battlenet silent",
})

-- Titles arrive after opening, too late for the rules above. The login window can ask
-- for a password, so it must never stay hidden.
hl.on("window.title", function(w)
    if not (w and w.class == "steam_app_default") then
        return
    end
    local hidden = w.workspace and w.workspace.name == "special:battlenet"
    if w.title == "Battle.net" and not hidden then
        hl.dispatch(hl.dsp.window.move({ workspace = "special:battlenet", follow = false, window = w }))
    elseif w.title == "Battle.net Login" and hidden then
        hl.dispatch(hl.dsp.window.move({ workspace = "2", follow = false, window = w }))
    end
    if w.title ~= "Battle.net Login" or w.floating then
        return
    end
    hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = 0, window = w }))
    hl.dispatch(hl.dsp.window.float({ action = "enable", window = w }))
    hl.dispatch(hl.dsp.window.resize({ x = 600, y = 700, window = w }))
    hl.dispatch(hl.dsp.window.center({ window = w }))
end)

-- WoW: still ws 2, but not forced fullscreen and the cursor isn't trapped,
-- so Alt+Tab / other monitor work. It maximizes itself (covers the scroller,
-- blocks resize), so ignore its requests; Super+F/M still work.
for name, m in pairs({ ["wow-by-class"] = { class = "^(?i)wow(classic)?\\.exe$" },
                       ["wow-by-title"] = { title = "^World of Warcraft$" } }) do
    hl.window_rule({
        name = name,
        match = m,
        fullscreen = false,
        confine_pointer = false,
        suppress_event = "fullscreen maximize fullscreenoutput",
    })
end

-- Card games (The Bazaar, MTG Arena): ws 2, windowed and full width. Add Steam app ids here.
-- nixos-config's game-fullscreen service skips the "windowed" tag; streams still fullscreen them.
hl.window_rule({
    name = "windowed-games",
    match = { class = "^steam_app_(1617400|2141910)$" },
    fullscreen = false,
    scrolling_width = 1.0,
    tag = "+windowed",
    suppress_event = "fullscreen maximize fullscreenoutput",
})

-- THE FINALS opens an untitled splash before the game; keep it floating at its own size.
hl.window_rule({
    name = "finals-splash-float",
    match = { class = "^steam_app_2073850$", title = "^$" },
    float = true,
    fullscreen = false,
})

-- Tearing (lower latency, VSync off + cap above 175). Tested 2026-11-02, no visible tears.
hl.window_rule({
    name = "finals-tearing",
    match = { class = "^steam_app_2073850$" },
    immediate = true,
})

-- Secondary Steam windows float, main window tiles. RE2 has no lookahead, so
-- float everything and un-float the main window below (later rules win).
hl.window_rule({
    name = "steam-secondary-float",
    match = { class = "^steam$" },
    float = true,
})

hl.window_rule({
    name = "steam-main-tile",
    match = { class = "^steam$", title = "Steam" },
    tile = true,
})

-- Comms / media on the Philips (workspace 12 = its "2")
-- Verify final classes with: hyprctl clients -j | jq '.[].class'
hl.window_rule({
    name = "vesktop-secondary",
    match = { class = "vesktop" },
    workspace = "12 silent",
})

-- Comms apps may yank focus on request (notification clicks jump to them);
-- global focus_on_activate stays false so Steam can't. Add new apps here.
hl.window_rule({
    name = "vesktop-focus-on-activate",
    match = { class = "vesktop" },
    focus_on_activate = true,
})

hl.window_rule({
    name = "signal-focus-on-activate",
    match = { class = "signal|Signal" },
    focus_on_activate = true,
})

hl.window_rule({
    name = "signal-secondary",
    match = { class = "signal|Signal" },
    workspace = "12 silent",
})

hl.window_rule({
    name = "sone-secondary",
    match = { class = "^sone$" },
    workspace = "12 silent",
})

-- Per-app opacity (focused / unfocused), same values as niri/windowrules.kdl.
hl.window_rule({
    name = "app-opacity",
    match = { class = "^(signal|vesktop|sone|spotify|obsidian)$" },
    opacity = "0.95 0.90",
})

-- Browsers fully opaque (overrides global inactive_opacity): translucent video looks wrong on the OLED.
hl.window_rule({
    name = "browser-opaque",
    match = { class = "^zen-beta$" },
    opacity = "1.0 override 1.0 override",
})

-- xdph screen-share picker: tiling + popin resized it under the cursor, eating the first clicks.
hl.window_rule({
    name = "share-picker-float",
    match = { class = "^hyprland-share-picker$" },
    float = true,
    center = true,
    pin = true,
    no_anim = true,
})

-- Opens with the game, so it must never take focus from it (workspace 11 = the Philips "1").
hl.window_rule({
    name = "deadlock-coach",
    match = { class = "^local\\.DeadlockCoach$" },
    workspace = "11 silent",
    no_initial_focus = true,
})

-- Webcam bubble (`webcam` toggle): small, on top, bottom-right, never takes focus.
hl.window_rule({
    name = "webcam-bubble",
    match = { class = "^webcam-bubble$" },
    float = true,
    pin = true,
    size = { 320, 180 },
    move = "(monitor_w-window_w-24) (monitor_h-window_h-24)",
    no_initial_focus = true,
    no_anim = true,
})

-- Optional layer blur for bars/shells: hl.layer_rule({ match = { namespace = ... }, blur = true })
-- (find the namespace with `hyprctl layers`).
