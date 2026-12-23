# Omarchy Window Guard

A small, native confirmation popup for **Omarchy 4** (Hyprland + Quickshell) so an accidental
**`Super + W`** or **`Super + Q`** never kills windows you want to protect (terminals, browsers,
editors, or any custom app you choose).

## What it does

- **Choose what to protect** in one simple TOML file (`~/.config/omarchy-window-guard/config.toml`)
  — toggle built-in categories (`terminals`, `browsers`, `editors`, `communication`, `media`),
  turn on `protect_all`, or add custom window classes and titles.
- **Unprotected windows** still close immediately as usual.
- **Protected terminal windows** show **what is running inside** (e.g., `Running: agy` or
  `Running: ssh`), with an optional `skip_idle_terminals` toggle.
- **Automatically matches your active Omarchy theme and font** — reads
  `~/.local/state/omarchy/current/theme/colors.toml` and uses Omarchy's `monospace` font alias
  with crisp square corners and no titlebar.
- **Upgrade-safe** — lives entirely in `~/.local/` and `~/.config/`, never touching `/usr/share/omarchy/`.

## Settings

Edit `~/.config/omarchy-window-guard/config.toml` (changes take effect immediately, no reload needed):

```toml
protect_all = false

[categories]
terminals = true        # foot, Alacritty, kitty, Ghostty, WezTerm, Konsole, Omarchy TUIs/agents
browsers = false        # Chrome, Chromium, Firefox, Brave, Zen, Vivaldi, Edge, LibreWolf
editors = false         # VS Code, Cursor, Windsurf, Zed, Antigravity, Neovide, Sublime, JetBrains, Plain
communication = false   # Slack, Discord, Vesktop, Telegram, Signal, Element, Thunderbird
media = false           # OBS, Blender, GIMP, Inkscape, Kdenlive, Omacut, DaVinci Resolve

[behavior]
skip_idle_terminals = false

[custom]
include_classes = []    # e.g. ["obsidian", "spotify"]
include_titles = []     # e.g. ["Gmail", "Figma"]
exclude_classes = []    # always close immediately (overrides categories & protect_all)
exclude_titles = []
```

Useful commands:
- See window classes currently open: `hyprctl clients -j | jq -r '.[].class' | sort -u`
- Test your rules without closing anything: `omarchy-window-guard --test google-chrome "Gmail"`

## Controls

- **Cancel (default):** Click **Cancel**, click outside the popup, or press **`Esc`**, **`N`**, or **`Enter`**
- **Switch button:** **`←` / `→`** or **`Tab`**
- **Close window:** Click **Close**, press **`Y`**, or select **Close** and press **`Enter`**

## Install

```sh
git clone https://github.com/anderskavcic/omarchy-window-guard.git
cd omarchy-window-guard
./install.sh
```

No `sudo` needed — `install.sh` installs the script, QML overlay, and default `config.toml`,
backs up `~/.config/hypr/bindings.lua`, wires `Super + W` / `Super + Q`, and reloads Hyprland.
Re-running `./install.sh` updates the scripts while keeping your `config.toml`.

## Uninstall

```sh
./uninstall.sh          # keeps ~/.config/omarchy-window-guard/config.toml
./uninstall.sh --purge  # also removes config.toml
```

## Requirements

- **Omarchy 4** (Hyprland Lua config, `quickshell`, `jq` — all included by default on Omarchy 4)

## Licence

MIT — see [LICENSE](LICENSE).
