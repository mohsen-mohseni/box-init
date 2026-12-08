#!/usr/bin/env bash
set -euo pipefail

echo "==> Setting up GNOME Dual-Monitor Alt+Tab (AATWS)..."

if ! command -v gnome-shell >/dev/null 2>&1 || ! command -v gnome-extensions >/dev/null 2>&1; then
    echo "ℹ️  GNOME Shell not detected. Skipping desktop setup."
    exit 0
fi

EXT_ID="4412" # Advanced Alt-Tab Window Switcher (AATWS)
SHELL_VER=$(gnome-shell --version | awk '{print $3}' | cut -d. -f1)
TMP_ZIP="$(mktemp --suffix=.zip)"
trap 'rm -f "$TMP_ZIP"' EXIT

echo "==> Querying official GNOME Extensions API for GNOME $SHELL_VER..."
INFO_JSON=$(curl -fsSL "https://extensions.gnome.org/extension-info/?pk=${EXT_ID}&shell_version=${SHELL_VER}")
DOWNLOAD_PATH=$(echo "$INFO_JSON" | grep -oE '"download_url":\s*"[^"]+"' | cut -d'"' -f4)
UUID=$(echo "$INFO_JSON" | grep -oE '"uuid":\s*"[^"]+"' | cut -d'"' -f4)

if [[ -z "$DOWNLOAD_PATH" || -z "$UUID" ]]; then
    echo "❌ Could not find compatible AATWS release for GNOME $SHELL_VER."
    exit 1
fi

echo "==> Downloading and installing $UUID (Rootless)..."
curl -fsSL "https://extensions.gnome.org${DOWNLOAD_PATH}" -o "$TMP_ZIP"
gnome-extensions install --force "$TMP_ZIP"
gnome-extensions enable "$UUID" || true

echo "✅ AATWS installed in ~/.local/share/gnome-shell/extensions/$UUID"
echo "ℹ️  Note: On Wayland, log out and log back in once to activate new GNOME extensions."
