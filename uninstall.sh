#!/bin/bash
#
# Uninstall Omarchy Terminal Guard and restore Omarchy's default Super+W / Super+Q
# window-closing bindings.

set -euo pipefail

bin_dest="${HOME}/.local/bin/safe-close-window"
qml_dir="${XDG_DATA_HOME:-$HOME/.local/share}/safe-close-dialog"
bindings="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/bindings.lua"

begin_marker="-- BEGIN omarchy-terminal-guard"
end_marker="-- END omarchy-terminal-guard"

echo "==> Removing installed files..."
rm -f "$bin_dest"
rm -rf "$qml_dir"

if [[ -f $bindings ]] && grep -Fq "$begin_marker" "$bindings"; then
  echo "==> Removing bindings from $bindings..."
  cp "$bindings" "${bindings}.bak.$(date +%s)"
  awk -v b="$begin_marker" -v e="$end_marker" '
    $0 == b { skip = 1; next }
    $0 == e { skip = 0; next }
    !skip { print }
  ' "$bindings" >"${bindings}.tmp"
  mv "${bindings}.tmp" "$bindings"
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "Uninstalled! Super+W and Super+Q are back to Omarchy defaults."
