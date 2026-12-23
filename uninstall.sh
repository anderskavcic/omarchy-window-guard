#!/bin/bash
#
# Uninstall Omarchy Window Guard and restore Omarchy's default Super+W / Super+Q
# window-closing bindings. Pass --purge to also delete config.toml.

set -euo pipefail

bin_dest="${HOME}/.local/bin/omarchy-window-guard"
qml_dir="${XDG_DATA_HOME:-$HOME/.local/share}/omarchy-window-guard"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-window-guard"
bindings="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/bindings.lua"

begin_marker="-- BEGIN omarchy-window-guard"
end_marker="-- END omarchy-window-guard"

echo "==> Removing installed files..."
rm -f "$bin_dest"
rm -rf "$qml_dir"

if [[ ${1:-} == "--purge" ]]; then
  echo "==> Removing config directory $config_dir..."
  rm -rf "$config_dir"
elif [[ -d $config_dir ]]; then
  echo "==> Kept your settings in $config_dir (pass --purge to remove)."
fi

if [[ -f $bindings ]] && grep -Fq -- "$begin_marker" "$bindings"; then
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
