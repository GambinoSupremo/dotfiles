local displays = require("displays")

hl.on("hyprland.start", function()
    -- NixOS imports the session environment and starts dependent services.
    hl.exec_cmd("hypr-session-bootstrap")

    -- Prefer the Hyprland portal stack; normally systemd/dbus activation should handle it.
    -- Do NOT manually start xdg-desktop-portal-wlr for this profile.

    -- GTK dark mode
    hl.exec_cmd([[gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark']])

    -- Set X11 primary output for older XWayland fullscreen apps / some Steam titles
    -- xrandr needs the connector name, so resolve the Alienware's at runtime.
    hl.exec_cmd(([[bash -lc 'sleep 2 && out=$(hyprctl monitors -j | jq -r --arg m %q ".[] | select(.model == \$m) | .name") && xrandr --output "$out" --primary']]):format(displays.mainModel))

    -- Shell / clipboard. Noctalia is started by its systemd user service
    -- (noctalia.service); launching it here too raced the service into start-limit-hit.
    hl.exec_cmd("wl-paste --watch cliphist store")

    -- Startup apps, placed directly onto desired workspaces
    hl.exec_cmd([[bash -lc "sleep 5 && mullvad-exclude vesktop"]], { workspace = "12" })
    hl.exec_cmd([[bash -lc "sleep 5 && signal-desktop --password-store=gnome-libsecret"]], { workspace = "12" })
    -- Sone starts later so it stacks under Signal (master appends new windows).
    hl.exec_cmd([[bash -lc "sleep 10 && sone"]], { workspace = "12" })
    -- Obsidian opens quietly on Philips ws 3 so Sync and the note trackers run all day.
    hl.exec_cmd([[bash -lc "sleep 5 && obsidian"]], { workspace = "13 silent" })
    -- Tuta starts hidden in the tray (-a) so mail notifications stay live.
    hl.exec_cmd([[bash -lc "sleep 8 && tutanota-desktop -a"]])
end)
