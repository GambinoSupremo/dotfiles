# dotfiles

Hyprland, Ghostty and shell settings for my Wayland desktop. I use Umbriel
daily and keep its configuration in
[nixos-config](https://github.com/GambinoSupremo/nixos-config), which
deploys parts of it at build time.

## What is deployed where

- **Deployed by NixOS** (copied by nixos-config `home/desktop/dotfiles.nix`,
  symlinked into `~/.config`) are `hypr/` and `ghostty/`. Mango and Niri are
  deployed only when enabled. NixOS also supplies the fallback `hypr/hyprland.conf`.
  Also consumed by NixOS: `starship/` (merged, not symlinked) and
  `fish/conf.d/shared.fish` (symlinked into `~/.config/fish/conf.d/`; on macOS,
  link the whole `fish/` directory to `~/.config/fish`). Wallpapers
  live in the separate wallpapers repo.
- **Linked live by NixOS**: `nvim/` (LazyVim). nixos-config links
  `~/.config/nvim` straight to this checkout (not the pinned input), so edits
  apply at once and lazy.nvim can update `lazy-lock.json`; commit that file.

## Where to edit

| Change | File |
|---|---|
| Hyprland startup and imports | `hypr/hyprland.lua`, `hypr/autostart.lua` |
| Monitor resolution, scale, HDR | `hypr/monitor.lua` |
| Workspace assignments | `hypr/workspaces.lua` |
| Layout switching | `hypr/layouts.lua` |
| Shortcuts | `hypr/bind.lua`, `mango/bind.conf`, `niri/binds.kdl` |
| Window rules | `hypr/rule.lua`, `mango/rule.conf`, `niri/windowrules.kdl` |
| Terminal | `ghostty/config` |
| Shell (Fish) | `fish/conf.d/shared.fish`, `fish/config.fish` |
| Prompt | `starship/starship.toml` |
| Neovim options and mappings | `nvim/lua/config/` |
| Neovim plugins and Nix support | `nvim/lua/plugins/` |

Open the checkout as a folder in Neovim or Zed. `.editorconfig` preserves
the four-space compositor style and two-space Neovim style. For Nix editing
tools, see [Neovim setup](nvim/INSTALL.md) and nixos-config's `docs/editing.md`.
Hyprland's `.luarc.json` points Lua tooling at the installed NixOS API stubs.

## Ground rules

- `hypr/autostart.lua` runs `hypr-session-bootstrap` from nixos-config.
- `apply` builds and publishes changes and refreshes the dotfiles pin.
  Neovim uses the live checkout above.
- Keep shared shortcuts in `hypr/bind.lua` and nixos-config's
  `home/desktop/umbriel/config.toml` in sync. Mango and Niri are paused.
  Mod+1..6 are per monitor everywhere (hypr: Alienware 1-6, Philips 11-16
  named 1-6). Hyprland layouts switch per workspace via `hypr/layouts.lua`
  (Mod+Ctrl+A/S/D pick tile/scroller/dwindle; choices saved in `~/.local/state/hypr/layouts.lua`).
- Mac-style editing keys: keyd (nixos-config) turns Super+Z/X/C/V into
  Ctrl+Z / Shift+Delete / Ctrl+Insert / Shift+Insert before any compositor
  sees them, even with Shift/Ctrl/Alt held. Never bind Super with Z, X, C or V.
- `nvim/lua/plugins/dankcolors.lua` is hand-curated — never regenerate.
- Monitor identity: niri uses identity strings, hypr EDID descriptions, mango
  monitor models — never port names (the DP-N index flips between boots).
- Colour: everything is SDR (sRGB). HDR is switched off on the AW3423DW,
  including for fullscreen games.
- VRR is off on the Alienware in hypr (`vrr=0`): with the RX 9070 XT its
  G-SYNC module stutters every fullscreen game. Mango (enabled) and Niri
  (disabled) have VRR off too.
- Noctalia runtime files (`mango/noctalia.conf`, `niri/noctalia.kdl`,
  `ghostty/themes/noctalia`, `hypr/noctalia.lua` on NixOS) are generated or
  overwritten by Noctalia — treat repo copies as seeds, not sources of truth.
