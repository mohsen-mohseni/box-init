#!/usr/bin/env bash
set -euo pipefail

# Clipboard history for the GNOME desktop: the Clipboard Indicator extension,
# installed for the current user only (no sudo) from the official GNOME
# Extensions API, then configured with gsettings.

echo "==> Setting up clipboard history (Clipboard Indicator)..."

if ! command -v gnome-shell >/dev/null 2>&1 || ! command -v gnome-extensions >/dev/null 2>&1; then
    echo "ℹ️  GNOME Shell not detected (server or another desktop). Skipping clipboard setup."
    exit 0
fi
if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
    echo "ℹ️  No desktop session here (for example over SSH). Run this on the laptop itself. Skipping."
    exit 0
fi

EXT_ID="779" # Clipboard Indicator, https://extensions.gnome.org/extension/779/
SHELL_VER=$(gnome-shell --version | awk '{print $3}' | cut -d. -f1)
TMP_ZIP="$(mktemp --suffix=.zip)"
trap 'rm -f "$TMP_ZIP"' EXIT

UUID="clipboard-indicator@tudmotu.com"
NEW_INSTALL=0
EXT_DIR="$HOME/.local/share/gnome-shell/extensions/$UUID"

echo "==> Checking the official GNOME Extensions website for GNOME $SHELL_VER..."
INFO_JSON=$(curl -fsSL "https://extensions.gnome.org/extension-info/?pk=${EXT_ID}&shell_version=${SHELL_VER}" 2>/dev/null || true)
DOWNLOAD_PATH=$(echo "$INFO_JSON" | grep -oE '"download_url":\s*"[^"]+"' | cut -d'"' -f4 || true)
LATEST=$(echo "$INFO_JSON" | python3 -I -c '
import sys, json
d = json.load(sys.stdin)
m = d.get("shell_version_map", {}).get(sys.argv[1]) or {}
print(m.get("version") or d.get("version", ""))' "$SHELL_VER" 2>/dev/null || true)
INSTALLED=$(python3 -I -c 'import sys,json; print(json.load(open(sys.argv[1])).get("version",""))' "$EXT_DIR/metadata.json" 2>/dev/null || true)

SUPPORTED=$(echo "$INFO_JSON" | python3 -I -c 'import sys,json; print("yes" if sys.argv[1] in json.load(sys.stdin).get("shell_version_map",{}) else "no")' "$SHELL_VER" 2>/dev/null || echo "yes")
if [[ -n "$DOWNLOAD_PATH" && "$SUPPORTED" == "no" ]]; then
    echo "⚠️  Clipboard Indicator has no release for GNOME $SHELL_VER yet; nothing installed or changed. Run this setup again later."
    exit 0
fi

if [[ -z "$DOWNLOAD_PATH" ]]; then
    if [[ -d "$EXT_DIR" ]]; then
        echo "⚠️  Couldn't check for a new Clipboard Indicator version (offline?); keeping the installed one."
    else
        echo "❌ Could not find a Clipboard Indicator release for GNOME $SHELL_VER (offline, or no build for this GNOME)."
        exit 1
    fi
elif [[ -n "$LATEST" && "$LATEST" == "$INSTALLED" && "${BOX_INIT_FORCE:-0}" != "1" ]]; then
    echo "✅ Clipboard Indicator is up to date (version $INSTALLED); no download needed."
else
    echo "==> Downloading Clipboard Indicator ${INSTALLED:+$INSTALLED → }version ${LATEST:-latest}..."
    if curl -fsSL "https://extensions.gnome.org${DOWNLOAD_PATH}" -o "$TMP_ZIP" && python3 -I -m zipfile -t "$TMP_ZIP" >/dev/null 2>&1; then
        [[ -d "$EXT_DIR" ]] || NEW_INSTALL=1
        gnome-extensions install --force "$TMP_ZIP"
    elif [[ -d "$EXT_DIR" ]]; then
        echo "⚠️  The download failed; keeping the installed Clipboard Indicator."
    else
        echo "❌ The Clipboard Indicator download failed."
        exit 1
    fi
fi

# Enable it. On Wayland, GNOME only sees a newly installed extension after the
# next login, so `gnome-extensions enable` fails; then add it to the list of
# enabled extensions directly, and it starts at the next login.
if ! gnome-extensions enable "$UUID" 2>/dev/null; then
    CURRENT=$(gsettings get org.gnome.shell enabled-extensions)
    UPDATED=$(python3 -I -c '
import ast, sys
cur = sys.argv[1].replace("@as ", "")
items = ast.literal_eval(cur) if cur.strip() else []
if sys.argv[2] not in items:
    items.append(sys.argv[2])
print(str(items))
' "$CURRENT" "$UUID")
    gsettings set org.gnome.shell enabled-extensions "$UPDATED"
fi

# Settings (applied on every run)
SCHEMA="org.gnome.shell.extensions.clipboard-indicator"
# Newer extension builds ship their settings schema uncompiled; compile a copy
SCHEMA_DIR="$EXT_DIR/schemas"
if [[ ! -f "$SCHEMA_DIR/gschemas.compiled" ]]; then
    SCHEMA_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_ZIP" "$SCHEMA_DIR"' EXIT
    if ! glib-compile-schemas --targetdir="$SCHEMA_DIR" "$EXT_DIR/schemas" 2>/dev/null; then
        echo "⚠️  Couldn't apply the settings (glib-compile-schemas missing); the extension uses its defaults."
        exit 0
    fi
fi
set_opt() { gsettings --schemadir "$SCHEMA_DIR" set "$SCHEMA" "$1" "$2"; }

set_opt history-size 100          # remember the last 100 copies
set_opt move-item-first true      # a picked item moves to the top of the list
# Super+Shift+V opens the history (plain Super+V is GNOME's notification list)
set_opt toggle-menu "['<Super><Shift>v']"
# The extension's other default shortcuts (Ctrl+F8 ... Ctrl+F12) would take
# keys from every app, including Neovim's Ctrl+F8 (breakpoint) and Ctrl+F12
# (file structure), and Ctrl+F10 would wipe the history. Turn them off; private
# mode and "clear history" stay available in the menu.
set_opt private-mode-binding "@as []"
set_opt clear-history "@as []"
set_opt prev-entry "@as []"
set_opt next-entry "@as []"

echo "✅ Clipboard Indicator is ready, settings applied ($EXT_DIR)"
echo "   Open the history with Super + Shift + V, or click the clipboard icon in the top bar."
if [[ "$NEW_INSTALL" == "1" ]]; then
    echo "ℹ️  On Wayland, log out and log back in once to activate it."
fi
