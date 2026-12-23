# Omarchy Terminal Guard

A small, native confirmation popup for **Omarchy 4** (Hyprland + Quickshell) so an accidental
**`Super + W`** or **`Super + Q`** never kills your active terminal session (like SSH, AI coding
agents, editors, or long-running commands).

## What it does

- **Normal apps** (Chrome, Slack, Folio, etc.) still close immediately as usual.
- **Terminal windows** (`foot`, Alacritty, kitty, Ghostty, Omarchy TUIs/agents) open a compact,
  centered confirmation popup showing **what is running inside** (e.g., `Running: agy` or `Running: ssh`).
- **Automatically matches your active Omarchy theme and font** — reads
  `~/.local/state/omarchy/current/theme/colors.toml` and uses Omarchy's `monospace` font alias
  with crisp square corners and no titlebar.
- **Upgrade-safe** — lives entirely in `~/.local/` and `~/.config/hypr/bindings.lua`, never
  touching `/usr/share/omarchy/`.

## Controls

- **Cancel (default):** Click **Cancel**, click outside the popup, or press **`Esc`**, **`N`**, or **`Enter`**
- **Switch button:** **`←` / `→`** or **`Tab`**
- **Close terminal:** Click **Close**, press **`Y`**, or select **Close** and press **`Enter`**

## Install

```sh
git clone https://github.com/anderskavcic/omarchy-terminal-guard.git
cd omarchy-terminal-guard
./install.sh
```

No `sudo` needed — `install.sh` backs up `~/.config/hypr/bindings.lua`, installs the script and
QML overlay under `~/.local/`, adds the `Super + W` / `Super + Q` bindings, and reloads Hyprland.

## Uninstall

```sh
./uninstall.sh
```

Removes the installed files and bindings and restores Omarchy's default instant close behavior.

## Requirements

- **Omarchy 4** (Hyprland Lua config, `quickshell`, `jq` — all included by default on Omarchy 4)

## Licence

MIT — see [LICENSE](LICENSE).
