-- Entry point; load order matters. noctalia.lua (colours) is written by Noctalia at
-- runtime and loaded optionally, so a missing file can't take every bind down with it.
-- NixOS generates displays.lua and the fallback hyprland.conf.

require("env")
require("monitor")
require("config")
-- Noctalia's apply.sh looks for the text require("noctalia") and appends one if missing.
local ok, noctalia = pcall(require, "noctalia")
if ok and type(noctalia) == "table" and noctalia.apply_theme then
    noctalia.apply_theme()
end
require("workspaces")
require("layouts")
require("rule")
require("bind")
require("autostart")
pcall(require, "font")
pcall(require, "nixos")
-- Binds and rules from a private config repo, when it's there. Hyprland only.
pcall(require, "private")
