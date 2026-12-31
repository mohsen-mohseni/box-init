#!/usr/bin/env bash
set -euo pipefail

# GNOME desktop extensions, installed for the current user only (no sudo) from
# the official GNOME Extensions API:
#   * Advanced Alt-Tab Window Switcher (AATWS): Alt+Tab per monitor
#   * Vitals: CPU, memory, temperature and network speed in the top bar

echo "==> Setting up GNOME desktop extensions..."

if ! command -v gnome-shell >/dev/null 2>&1 || ! command -v gnome-extensions >/dev/null 2>&1; then
    echo "ℹ️  GNOME Shell not detected. Skipping desktop setup."
    exit 0
fi

SHELL_VER=$(gnome-shell --version | awk '{print $3}' | cut -d. -f1)
TMP_ZIP="$(mktemp --suffix=.zip)"
trap 'rm -f "$TMP_ZIP"' EXIT

# install_extension <id on extensions.gnome.org> <name>; prints the UUID
install_extension() {
    local id="$1" name="$2" info path uuid
    echo "==> Querying official GNOME Extensions API: $name (GNOME $SHELL_VER)..." >&2
    info=$(curl -fsSL "https://extensions.gnome.org/extension-info/?pk=${id}&shell_version=${SHELL_VER}")
    path=$(echo "$info" | grep -oE '"download_url":\s*"[^"]+"' | cut -d'"' -f4)
    uuid=$(echo "$info" | grep -oE '"uuid":\s*"[^"]+"' | cut -d'"' -f4)
    if [[ -z "$path" || -z "$uuid" ]]; then
        echo "❌ Could not find a $name release for GNOME $SHELL_VER." >&2
        return 1
    fi
    echo "==> Downloading and installing $uuid (Rootless)..." >&2
    curl -fsSL "https://extensions.gnome.org${path}" -o "$TMP_ZIP"
    gnome-extensions install --force "$TMP_ZIP" >&2
    enable_extension "$uuid" >&2
    echo "$uuid"
}

# On Wayland, GNOME only sees a newly installed extension after the next login,
# so `gnome-extensions enable` fails; then add it to the enabled list directly
# and it starts at the next login.
enable_extension() {
    local uuid="$1" current updated
    gnome-extensions enable "$uuid" 2>/dev/null && return 0
    current=$(gsettings get org.gnome.shell enabled-extensions)
    updated=$(python3 -I -c '
import ast, sys
cur = sys.argv[1].replace("@as ", "")
items = ast.literal_eval(cur) if cur.strip() else []
if sys.argv[2] not in items:
    items.append(sys.argv[2])
print(str(items))
' "$current" "$uuid")
    gsettings set org.gnome.shell enabled-extensions "$updated"
}

FAILED=0

# Alt+Tab per monitor
if AATWS_UUID=$(install_extension 4412 "Advanced Alt-Tab Window Switcher"); then
    echo "✅ AATWS installed in ~/.local/share/gnome-shell/extensions/$AATWS_UUID"
else
    FAILED=1
fi

# System monitor in the top bar
if VITALS_UUID=$(install_extension 1460 "Vitals"); then
    echo "✅ Vitals installed in ~/.local/share/gnome-shell/extensions/$VITALS_UUID"
    # Settings. Vitals ships its settings schema uncompiled, so compile a copy
    # for gsettings (GNOME Shell handles the extension's own copy itself).
    schemas="$HOME/.local/share/gnome-shell/extensions/$VITALS_UUID/schemas"
    compiled="$(mktemp -d)"
    if command -v glib-compile-schemas >/dev/null 2>&1 && glib-compile-schemas --targetdir="$compiled" "$schemas"; then
        vset() { gsettings --schemadir "$compiled" set org.gnome.shell.extensions.vitals "$1" "$2"; }
        # Top bar: CPU, memory, hottest temperature sensor, download speed.
        # Click it for everything else (fans, disks, upload, battery…).
        vset hot-sensors "['_processor_usage_', '_memory_usage_', '__temperature_max__', '__network-rx_max__']"
        # Vitals asks an outside website for your public IP every minute by default; don't
        vset include-public-ip false
        # Middle of the top bar, next to the clock (0 left, 1 center, 2 right)
        vset position-in-panel 1
    else
        echo "⚠️  Couldn't apply Vitals settings (glib-compile-schemas missing); it uses its defaults." >&2
    fi
    rm -rf "$compiled"
else
    FAILED=1
fi

echo "ℹ️  On Wayland, log out and log back in once to activate new GNOME extensions."
exit "$FAILED"
