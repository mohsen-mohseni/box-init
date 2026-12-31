#!/usr/bin/env bash
set -euo pipefail

echo "==> Setting up ble.sh (Pre-built official release, Rootless)..."

for cmd in curl tar xz; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "❌ Error: '$cmd' is required. Please install it first."
        exit 1
    fi
done

INSTALL_DIR="$HOME/.local/share/blesh"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# Download only when the latest release differs from the installed one (the
# release file name is remembered in $INSTALL_DIR/.box-init-release)
MARKER="$INSTALL_DIR/.box-init-release"
DOWNLOAD_URL=$(curl -fsSL https://api.github.com/repos/akinomyoga/ble.sh/releases/latest 2>/dev/null \
    | grep -oE 'https://github.com/akinomyoga/ble\.sh/releases/download/[^"]+\.tar\.xz' \
    | head -n 1 || true)
LATEST="${DOWNLOAD_URL##*/}"
INSTALLED="$(cat "$MARKER" 2>/dev/null || true)"

if [[ -z "$DOWNLOAD_URL" ]]; then
    if [[ -f "$INSTALL_DIR/ble.sh" ]]; then
        echo "⚠️  Couldn't check for a new ble.sh release (offline?); keeping the installed one."
    else
        echo "❌ Error: Could not resolve latest ble.sh release URL from GitHub."
        exit 1
    fi
elif [[ -f "$INSTALL_DIR/ble.sh" && "$LATEST" == "$INSTALLED" && "${BOX_INIT_FORCE:-0}" != "1" ]]; then
    echo "✅ ble.sh is up to date ($INSTALLED); no download needed."
else
    echo "==> Downloading: $DOWNLOAD_URL${INSTALLED:+ (installed: $INSTALLED)}"
    # Unpack next to the old install and swap only when it's complete
    if curl -fsSL "$DOWNLOAD_URL" -o "$TMP_DIR/blesh.tar.xz" &&
        mkdir -p "$TMP_DIR/new" &&
        tar -xJf "$TMP_DIR/blesh.tar.xz" -C "$TMP_DIR/new" --strip-components=1 &&
        [[ -f "$TMP_DIR/new/ble.sh" ]]; then
        echo "==> Installing to $INSTALL_DIR..."
        rm -rf "$INSTALL_DIR"
        mkdir -p "$(dirname "$INSTALL_DIR")"
        mv "$TMP_DIR/new" "$INSTALL_DIR"
        echo "$LATEST" > "$MARKER"
    elif [[ -f "$INSTALL_DIR/ble.sh" ]]; then
        echo "⚠️  The download failed; keeping the installed ble.sh."
    else
        echo "❌ The ble.sh download failed."
        exit 1
    fi
fi

BLERC="$HOME/.blerc"
touch "$BLERC"
if ! grep -Fq "ble-face auto_complete=" "$BLERC"; then
    echo "ble-face auto_complete=fg=242" >> "$BLERC"
fi

echo "✅ ble.sh is ready in $INSTALL_DIR (no sudo used)."
if ! grep -q "bashrc.devkit" "$HOME/.bashrc" 2>/dev/null; then
    echo "ℹ️  Also set up the 'bash' module: it's what loads ble.sh in every new terminal."
else
    echo "   Open a new terminal to use it."
fi
