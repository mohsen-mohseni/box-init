#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"
CONFIG_FILE="$CONFIG_DIR/config"
LOCAL_BIN="$HOME/.local/bin"

echo "==> Deploying Ghostty configuration..."
mkdir -p "$CONFIG_DIR" "$LOCAL_BIN"

if [[ -f "$CONFIG_FILE" ]]; then
    BACKUP="${CONFIG_FILE}.bak.$(date +%Y%m%d-%H%M%S)"
    echo "📦 Backing up existing config to $BACKUP"
    cp "$CONFIG_FILE" "$BACKUP"
fi

cp "$SCRIPT_DIR/config.ghostty" "$CONFIG_FILE"
echo "✅ Config placed at $CONFIG_FILE"

if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
    echo "ℹ️  Headless environment detected (no GUI). Skipping Ghostty binary installation."
    exit 0
fi

if command -v ghostty >/dev/null 2>&1; then
    echo "ℹ️  Ghostty is already installed ($(ghostty --version | head -n 1))."
    exit 0
fi

echo "==> Fetching latest official Ghostty AppImage (Rootless)..."
ARCH="$(uname -m)"
DOWNLOAD_URL=$(curl -fsSL https://api.github.com/repos/ghostty-org/ghostty/releases/latest \
    | grep -oE "https://github.com/ghostty-org/ghostty/releases/download/[^\"]+${ARCH}\.AppImage" \
    | head -n 1 || true)

if [[ -z "$DOWNLOAD_URL" ]]; then
    echo "⚠️  Could not find an official AppImage for architecture: $ARCH."
    echo "   Alternative rootless install via Flatpak:"
    echo "   flatpak install --user flathub com.mitchellh.ghostty"
    exit 0
fi

curl -fsSL "$DOWNLOAD_URL" -o "$LOCAL_BIN/ghostty"
chmod +x "$LOCAL_BIN/ghostty"

echo "✅ Ghostty installed at $LOCAL_BIN/ghostty"
