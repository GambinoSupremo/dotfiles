-- General config: look & feel, input, animations. Mirrors the non-include
-- portion of mango/config.conf (mango-key equivalents noted inline).
local profile = io.open(os.getenv("HOME") .. "/.local/state/window-style.toml", "r")
local sharp = profile and profile:read("*l") == "# Sharp"
if profile then profile:close() end

hl.config({
    general = {
        gaps_in          = 5,         -- mango gappih/gappiv = 5
        gaps_out         = 10,        -- mango gappoh/gappov = 10
        border_size      = 2,         -- mango borderpx = 2
        layout           = "dwindle", -- swap to "scrolling" later if you want per-tag layouts
        resize_on_border = false,
        allow_tearing    = true,      -- only windows with immediate = true (see rule.lua)
    },

    decoration = {
        rounding           = sharp and 0 or 6,
        active_opacity     = 1.0, -- mango focused_opacity
        inactive_opacity   = 0.98,
        fullscreen_opacity = 1.0, -- mango unfocused_opacity

        blur               = {
            enabled  = not sharp,
            size     = 5, -- mango blur_params_radius
            passes   = 2, -- mango blur_params_num_passes
            vibrancy = 0.1696,
            variant  = 0, -- kawase (plain; 1 = frost)
        },

        shadow             = {
            enabled      = not sharp,
            range        = 10,               -- mango shadows_size
            render_power = 3,
            color        = "rgba(000000ff)", -- overridden in noctalia.lua
        },
    },

    animations = {
        enabled = true,
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = true,
        focus_on_activate       = false, -- OFF globally (Steam steals focus);
                                         -- per-app exceptions live in rule.lua.
    },

    render = {
        -- No HDR switching for fullscreen content; SDR only.
        cm_auto_hdr = false,
        cm_sdr_eotf = "default",
    },

    dwindle = {
        preserve_split = true,
    },

    group = {
        groupbar = {
            enabled          = true,
            height           = 18,
            font_size        = 11,
            render_titles    = true,
            gradients        = true,
            rounding         = 4,
            indicator_height = 2,
        },
    },

    input = {
        kb_layout          = "us", -- mango xkb_rules_layout
        repeat_rate        = 25,   -- mango repeat_rate
        repeat_delay       = 600,  -- mango repeat_delay
        follow_mouse       = 1,
        sensitivity        = 0,
        accel_profile      = "flat", -- 1:1 raw input, no accel curve
        numlock_by_default = true, -- mango numlockon = 1; keeps numpad game binds stable
        touchpad           = {
            natural_scroll       = false, -- mango trackpad_natural_scrolling = 0
            tap_to_click         = true,
            drag_lock            = true,
            disable_while_typing = true,
        },
    },
})

-- Animation curves — bezier values lifted from your mango/config.conf
hl.curve("openCurve", { type = "bezier", points = { { 0.46, 1.0 }, { 0.29, 1 } } })
hl.curve("moveCurve", { type = "bezier", points = { { 0.46, 1.0 }, { 0.29, 1 } } })
hl.curve("closeCurve", { type = "bezier", points = { { 0.08, 0.92 }, { 0, 1 } } })
hl.curve("fadeCurve", { type = "bezier", points = { { 0.46, 1.0 }, { 0.29, 1 } } })

-- Hyprland animation speeds are in 100ms units; mango durations were in ms.
-- 400ms open → speed 4.  500ms move → speed 5.  100ms close → speed 1.
hl.animation({ leaf = "windowsIn", enabled = true, speed = sharp and 2.5 or 4, bezier = "openCurve", style = sharp and "popin 97%" or "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1, bezier = "closeCurve", style = "popin 80%" })
hl.animation({ leaf = "windows", enabled = true, speed = sharp and 3 or 5, bezier = "moveCurve" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "moveCurve" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "fadeCurve" })
hl.animation({ leaf = "workspaces", enabled = true, speed = sharp and 2.8 or 3.5, bezier = "openCurve", style = "fade" })
