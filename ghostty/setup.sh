#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"
CONFIG_FILE="$CONFIG_DIR/config"
LOCAL_BIN="$HOME/.local/bin"

echo "==> Deploying Ghostty configuration..."
mkdir -p "$CONFIG_DIR" "$LOCAL_BIN"

# Back up the config only if you changed it since box-init placed it
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/box-init"
HASH_FILE="$STATE/ghostty-config.sha"
mkdir -p "$STATE"
if [[ -f "$CONFIG_FILE" ]]; then
    current=$(sha256sum "$CONFIG_FILE" | cut -d' ' -f1)
    if [[ "$current" == "$(cat "$HASH_FILE" 2>/dev/null)" ]] || cmp -s "$CONFIG_FILE" "$SCRIPT_DIR/config.ghostty"; then
        echo "==> The config has no local changes; replacing it without a backup."
    else
        BACKUP="${CONFIG_FILE}.bak.$(date +%Y%m%d-%H%M%S)"
        echo "📦 The config has local changes: backing it up to $BACKUP"
        cp "$CONFIG_FILE" "$BACKUP"
    fi
fi

cp "$SCRIPT_DIR/config.ghostty" "$CONFIG_FILE"
sha256sum "$CONFIG_FILE" | cut -d' ' -f1 > "$HASH_FILE"
echo "✅ Config placed at $CONFIG_FILE"

if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
    echo "ℹ️  No desktop here: only the config was placed (Ghostty belongs on the laptop)."
    exit 0
fi

if command -v ghostty >/dev/null 2>&1; then
    echo "✅ Ghostty is installed ($(ghostty --version 2>/dev/null | head -n 1)). Reload the config with Ctrl+Shift+, or restart Ghostty."
    exit 0
fi

# Ghostty publishes no Linux binaries on GitHub, so the app itself is installed
# from Flatpak (no sudo with --user) or your package manager
echo "ℹ️  Ghostty isn't installed. The config is ready; install the app (no sudo) with:"
echo "   flatpak install --user flathub com.mitchellh.ghostty"
echo "   Then restart Ghostty to load the config."
