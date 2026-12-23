#!/bin/bash
#
# Install Omarchy Window Guard into ~/.local and ~/.config, and wire
# Super+W / Super+Q in ~/.config/hypr/bindings.lua. Safe to re-run (idempotent).

set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
bin_dest="${HOME}/.local/bin/omarchy-window-guard"
qml_dest="${XDG_DATA_HOME:-$HOME/.local/share}/omarchy-window-guard/shell.qml"
config_dest="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-window-guard/config.toml"
bindings="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/bindings.lua"

begin_marker="-- BEGIN omarchy-window-guard"
end_marker="-- END omarchy-window-guard"

echo "==> Installing script and QML overlay..."
install -Dm755 "$repo_dir/bin/omarchy-window-guard" "$bin_dest"
install -Dm644 "$repo_dir/qml/shell.qml" "$qml_dest"

if [[ ! -f $config_dest ]]; then
  echo "==> Installing default config to $config_dest..."
  install -Dm644 "$repo_dir/config/config.toml" "$config_dest"
else
  echo "==> Keeping existing config at $config_dest."
fi

echo "==> Updating $bindings..."
mkdir -p "$(dirname "$bindings")"
touch "$bindings"

if ! grep -Fq -- "$begin_marker" "$bindings"; then
  cp "$bindings" "${bindings}.bak.$(date +%s)"
  cat >>"$bindings" <<EOF

$begin_marker
o.rebind("SUPER + W", "Close window (Window Guard)", "$bin_dest")
o.rebind("SUPER + Q", "Close window (Window Guard)", "$bin_dest")
$end_marker
EOF
else
  echo "    Bindings already present; leaving $bindings unchanged."
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland..."
  hyprctl reload >/dev/null 2>&1 || true
  errors=$(hyprctl configerrors 2>/dev/null || true)
  if [[ -n $errors ]]; then
    echo "Warning: hyprctl configerrors reported:" >&2
    echo "$errors" >&2
  fi
fi

echo "Done! Edit $config_dest to choose which windows to protect."
