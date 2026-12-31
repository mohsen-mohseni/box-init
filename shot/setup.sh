#!/usr/bin/env bash
set -euo pipefail

# Installs the `shot` command (send screenshots from the laptop to the server)
# into ~/.local/bin. Meant for the laptop; harmless elsewhere.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_BIN="$HOME/.local/bin"

echo "==> Installing the shot command..."
mkdir -p "$LOCAL_BIN"
cp "$SCRIPT_DIR/shot" "$LOCAL_BIN/shot"
chmod +x "$LOCAL_BIN/shot"
echo "✅ Installed $LOCAL_BIN/shot"

if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
    echo "ℹ️  No desktop here: shot is meant for the laptop that takes the screenshots."
else
    echo "   Take a screenshot (Print Screen), then run: shot"
    echo "   The first run asks for the server's SSH host (as in ~/.ssh/config)."
fi
