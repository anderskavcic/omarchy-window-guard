#!/bin/bash
#
# Install Omarchy Terminal Guard into ~/.local and wire Super+W / Super+Q
# in ~/.config/hypr/bindings.lua. Safe to re-run (idempotent).

set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
bin_dest="${HOME}/.local/bin/safe-close-window"
qml_dest="${XDG_DATA_HOME:-$HOME/.local/share}/safe-close-dialog/shell.qml"
bindings="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/bindings.lua"

begin_marker="-- BEGIN omarchy-terminal-guard"
end_marker="-- END omarchy-terminal-guard"

echo "==> Installing script and QML overlay..."
install -Dm755 "$repo_dir/bin/safe-close-window" "$bin_dest"
install -Dm644 "$repo_dir/qml/shell.qml" "$qml_dest"

echo "==> Updating $bindings..."
mkdir -p "$(dirname "$bindings")"
touch "$bindings"

if ! grep -Fq "$begin_marker" "$bindings"; then
  cp "$bindings" "${bindings}.bak.$(date +%s)"
  cat >>"$bindings" <<EOF

$begin_marker
o.rebind("SUPER + W", "Close window (confirm terminals)", "$bin_dest")
o.rebind("SUPER + Q", "Close window (confirm terminals)", "$bin_dest")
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

echo "Done! Press Super+W on any terminal window to test."
