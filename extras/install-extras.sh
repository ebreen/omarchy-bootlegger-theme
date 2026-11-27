#!/usr/bin/env bash
# Optional installer for Bootlegger's interactive Quickshell plugins & live
# 10-pressing re-inker (Record Crate bar widget + Liquid-Light GLSL shader +
# `bootlegger-switch` CLI + reversible enter/leave hooks).
#
# The base Omarchy theme works standalone via `omarchy theme install` with no
# scripts required. Run this only if you want the optional live plugins.
#
# Usage:
#   ./extras/install-extras.sh            Install & enable optional plugins
#   ./extras/install-extras.sh --remove   Cleanly remove optional plugins/hooks

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"

HUB="$HOME/.config/omarchy/bootlegger"
PLUGINS="$HOME/.config/omarchy/plugins"
HOOKS="$HOME/.config/omarchy/hooks/theme-set.d"
BIN="$HOME/.local/bin"

if [[ "${1:-}" == "--remove" || "${1:-}" == "--uninstall" ]]; then
  echo "Removing Bootlegger optional plugins and hooks..."
  rm -f "$HOOKS/86-bootlegger" "$HOOKS/98-bootlegger" "$BIN/bootlegger-switch"
  rm -rf "$PLUGINS/ebreen.bootlegger" "$PLUGINS/ebreen.bootlegger-stage" "$HUB"
  echo "Done. Run 'omarchy theme set <other-theme>' and 'omarchy restart shell' if needed."
  exit 0
fi

echo "Installing Bootlegger optional hub, Record Crate, and Liquid-Light stage..."
mkdir -p "$HUB" "$PLUGINS" "$HOOKS" "$BIN"

cp -a "$SCRIPT_DIR/bootlegger/." "$HUB/"
chmod +x "$HUB"/*.py
ln -sf "$HUB/switch_stop.py" "$BIN/bootlegger-switch"

rm -rf "$PLUGINS/ebreen.bootlegger" "$PLUGINS/ebreen.bootlegger-stage"
cp -a "$SCRIPT_DIR/plugins/ebreen.bootlegger" "$PLUGINS/ebreen.bootlegger"
cp -a "$SCRIPT_DIR/plugins/ebreen.bootlegger-stage" "$PLUGINS/ebreen.bootlegger-stage"

# Compile shader locally if Qt6 qsb is present (also ships precompiled .qsb)
if [[ -x /usr/lib/qt6/bin/qsb ]]; then
  /usr/lib/qt6/bin/qsb --glsl "100 es,120,150,330" --hlsl 50 --msl 12 \
    -o "$PLUGINS/ebreen.bootlegger-stage/shaders/liquid.frag.qsb" \
    "$PLUGINS/ebreen.bootlegger-stage/shaders/liquid.frag"
fi

cat > "$HOOKS/86-bootlegger" <<'EOF'
#!/bin/bash
python3 "$HOME/.config/omarchy/bootlegger/desktop.py" pre "${1:-}" || true
EOF
cat > "$HOOKS/98-bootlegger" <<'EOF'
#!/bin/bash
python3 "$HOME/.config/omarchy/bootlegger/desktop.py" post "${1:-}" || true
EOF
chmod +x "$HOOKS/86-bootlegger" "$HOOKS/98-bootlegger"

# Regenerate stops.json with the local user's $HOME paths
python3 "$HUB/build.py" red-rocks-22

echo ""
echo "Installed! Activate with:"
echo "  omarchy theme set bootlegger"
echo "  omarchy restart shell"
echo ""
echo "Then click 'RED ROCKS ’22' in the top bar or run: bootlegger-switch --list"
