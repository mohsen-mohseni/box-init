#!/usr/bin/env bash
set -euo pipefail

# GNOME desktop extensions, installed for the current user only (no sudo) from
# the official GNOME Extensions API. Every extension is optional.
# Extensions already installed are always updated, without asking.
#
#   ./setup.sh                 ask about each extension not installed yet
#   ./setup.sh --laptop        the same, asking only about laptop/both extensions
#   ./setup.sh --server        the same, asking only about server/both extensions
#   ./setup.sh --all           install all of them without asking
#   ./setup.sh --only a,b      install these (keys from --list) without asking
#   ./setup.sh --list          print key|where|name|description of every extension
#   ./setup.sh --list-ids      the same with the extensions.gnome.org id and UUID
#
# install.sh asks about each extension itself and then runs --only.
# `./install.sh --update` runs this with BOX_INIT_UPDATE=1: it only updates the
# extensions already installed and never asks.

# key | where (laptop / server / both) | extensions.gnome.org id | UUID | name | what it does
# GNOME extensions only work in a GNOME desktop session, so all are laptop-only.
EXTENSIONS=(
    "aatws|laptop|4412|advanced-alt-tab@G-dH.github.com|Advanced Alt-Tab|Alt+Tab shows only the windows of the current monitor"
    "vitals|laptop|1460|Vitals@CoreCoding.com|Vitals|CPU, memory, temperature and network speed in the top bar"
    "searchlight|laptop|5489|search-light@icedman.github.com|Search Light|Spotlight-style search box for apps, files and settings (Super+F)"
    "gsconnect|laptop|1319|gsconnect@andyholmes.github.io|GSConnect|Android phone integration: notifications, shared clipboard, files, SMS (needs the KDE Connect app on the phone)"
    "blur|laptop|3193|blur-my-shell@aunetx|Blur my Shell|Frosted-glass blur behind the top bar, dock and overview"
    "rounded|laptop|7048|rounded-window-corners@fxgn|Rounded Window Corners|Rounded corners on every window"
)

MODE="ask" ONLY_KEYS="" FOR=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --all) MODE="all" ;;
        --only)
            MODE="only"
            ONLY_KEYS=",${2:-},"
            shift
            ;;
        --laptop | --server) FOR="${1#--}" ;;
        --list-ids)
            printf '%s\n' "${EXTENSIONS[@]}"
            exit 0
            ;;
        --list)
            for entry in "${EXTENSIONS[@]}"; do
                IFS='|' read -r key where id uuid name desc <<<"$entry"
                echo "$key|$where|$name|$desc"
            done
            exit 0
            ;;
        *)
            echo "Unknown option: $1 (see the top of this script)"
            exit 1
            ;;
    esac
    shift
done
UPDATE_ONLY="${BOX_INIT_UPDATE:-0}"

where_label() {
    case "$1" in
        laptop) echo "💻 laptop only" ;;
        server) echo "🖥️  server only" ;;
        both) echo "💻🖥️  laptop & server" ;;
    esac
}

echo "==> Setting up GNOME desktop extensions..."

if ! command -v gnome-shell >/dev/null 2>&1 || ! command -v gnome-extensions >/dev/null 2>&1; then
    echo "ℹ️  GNOME Shell not detected. Skipping desktop setup."
    exit 0
fi


EXT_DIR="$HOME/.local/share/gnome-shell/extensions"
SHELL_VER=$(gnome-shell --version | awk '{print $3}' | cut -d. -f1)
TMP_ZIP="$(mktemp --suffix=.zip)"
COMPILED="$(mktemp -d)"
trap 'rm -rf "$TMP_ZIP" "$COMPILED"' EXIT


# install_extension <id> <uuid> <name>: install, or update if a newer version
# is out (an installed extension with the latest version is left as it is)
install_extension() {
    local id="$1" uuid="$2" name="$3" info path latest installed
    info=$(curl -fsSL "https://extensions.gnome.org/extension-info/?pk=${id}&shell_version=${SHELL_VER}" 2>/dev/null || true)
    path=$(echo "$info" | grep -oE '"download_url":\s*"[^"]+"' | cut -d'"' -f4 || true)
    if [[ -z "$path" ]]; then
        if [[ -d "$EXT_DIR/$uuid" ]]; then
            echo "⚠️  Couldn't check for a new $name version (offline?); keeping the installed one."
            enable_extension "$uuid"
            return 0
        fi
        echo "❌ No $name release for GNOME $SHELL_VER (offline, or no build for this GNOME)."
        return 1
    fi
    # The website falls back to the newest release even when it doesn't support
    # this GNOME version; GNOME then refuses to load it ("OUT OF DATE")
    local supported
    supported=$(echo "$info" | python3 -I -c '
import sys, json
m = json.load(sys.stdin).get("shell_version_map", {})
ver = sys.argv[1]
if ver in m:
    print("yes")
else:
    nums = sorted(int(k) for k in m if k.isdigit())
    print("no:" + (str(nums[-1]) if nums else "?"))
' "$SHELL_VER" 2>/dev/null || echo "yes")
    if [[ "$supported" == no:* ]]; then
        echo "⚠️  $name has no release for GNOME $SHELL_VER yet (the newest supports up to GNOME ${supported#no:})."
        if [[ -d "$EXT_DIR/$uuid" ]]; then
            echo "   The installed copy stays (GNOME shows it as OUT OF DATE and doesn't load it); it's updated automatically once a GNOME $SHELL_VER release is out."
        else
            echo "   Not installed. Run this setup again later to check for a GNOME $SHELL_VER release."
        fi
        return 3
    fi
    latest=$(echo "$info" | python3 -I -c '
import sys, json
d = json.load(sys.stdin)
m = d.get("shell_version_map", {}).get(sys.argv[1]) or {}
print(m.get("version") or d.get("version", ""))' "$SHELL_VER" 2>/dev/null || true)
    installed=$(grep -oE '"version":\s*[0-9]+' "$EXT_DIR/$uuid/metadata.json" 2>/dev/null | grep -oE '[0-9]+$' || true)
    if [[ -n "$latest" && "$latest" == "$installed" && "${BOX_INIT_FORCE:-0}" != "1" ]]; then
        echo "✅ $name is up to date (version $installed); no download needed."
        enable_extension "$uuid"
        return 0
    fi
    echo "==> Downloading $name ${installed:+$installed → }version ${latest:-latest} for GNOME $SHELL_VER..."
    if curl -fsSL "https://extensions.gnome.org${path}" -o "$TMP_ZIP" && python3 -I -m zipfile -t "$TMP_ZIP" >/dev/null 2>&1 &&
        gnome-extensions install --force "$TMP_ZIP"; then
        enable_extension "$uuid"
    elif [[ -d "$EXT_DIR/$uuid" ]]; then
        echo "⚠️  The $name download failed; keeping the installed one."
        enable_extension "$uuid"
    else
        echo "❌ The $name download failed."
        return 1
    fi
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

# ext_set <uuid> <schema> <key> <value>: change an extension setting. Some
# extensions ship their settings schema uncompiled, so compile a copy first.
ext_set() {
    local uuid="$1" schema="$2" key="$3" value="$4" src="$EXT_DIR/$1/schemas" dir="$COMPILED/$1"
    if [[ ! -d "$dir" ]]; then
        mkdir -p "$dir"
        if [[ -f "$src/gschemas.compiled" ]]; then
            cp "$src"/* "$dir/"
        elif ! command -v glib-compile-schemas >/dev/null 2>&1 || ! glib-compile-schemas --targetdir="$dir" "$src"; then
            echo "⚠️  Couldn't apply settings for $uuid (glib-compile-schemas missing); it uses its defaults."
            return 0
        fi
    fi
    gsettings --schemadir "$dir" set "$schema" "$key" "$value"
}

# Warn if a shortcut is already used by GNOME (so two things don't fight over it)
warn_if_shortcut_taken() {
    local accel="$1" what="$2" schema
    for schema in org.gnome.desktop.wm.keybindings org.gnome.shell.keybindings \
        org.gnome.mutter.keybindings org.gnome.settings-daemon.plugins.media-keys; do
        if gsettings list-recursively "$schema" 2>/dev/null | grep -qiF "'$accel'"; then
            echo "⚠️  $accel ($what) is also used by a GNOME shortcut. Change one of them in Settings → Keyboard."
            return
        fi
    done
}

# Settings box-init applies (again on every update)
configure() {
    local key="$1" uuid="$2"
    case "$key" in
        vitals)
            local s=org.gnome.shell.extensions.vitals
            # Vitals reads disk space through libgtop; without it, Storage says "No Data"
            if ! ls /usr/lib/*/girepository-1.0/GTop-2.0.typelib /usr/lib/girepository-1.0/GTop-2.0.typelib >/dev/null 2>&1; then
                echo "ℹ️  Vitals: Storage will show \"No Data\" until libgtop is installed (one-time, needs sudo):"
                echo "     sudo apt install gir1.2-gtop-2.0    (then log out and back in)"
            fi
            # Top bar: CPU, memory, hottest temperature sensor, download speed
            ext_set "$uuid" "$s" hot-sensors "['_processor_usage_', '_memory_usage_', '__temperature_max__', '__network-rx_max__']"
            # Vitals asks an outside website for your public IP every minute by default; don't
            ext_set "$uuid" "$s" include-public-ip false
            # Middle of the top bar, next to the clock (0 left, 1 center, 2 right)
            ext_set "$uuid" "$s" position-in-panel 1
            ;;
        searchlight)
            local s=org.gnome.shell.extensions.search-light
            # No shortcut by default. Super+F: Super+Space switches the keyboard
            # layout in GNOME, Ctrl+Space is completion in Neovim.
            ext_set "$uuid" "$s" shortcut-search "['<Super>f']"
            warn_if_shortcut_taken "<Super>f" "Search Light"
            ext_set "$uuid" "$s" blur-background false # keep it light: no extra blur pass
            ;;
        blur)
            local s=org.gnome.shell.extensions.blur-my-shell
            # Light on the GPU: top bar and dock blur the wallpaper once ("static"),
            # menus too; windows of apps are never blurred (the costly part).
            ext_set "$uuid" "$s.panel" static-blur true
            ext_set "$uuid" "$s.dash-to-dock" static-blur true
            ext_set "$uuid" "$s.popup" static-blur true
            ext_set "$uuid" "$s.applications" blur false
            ;;
        # aatws, gsconnect, rounded: their defaults are already right
        #   rounded: maximized/fullscreen windows and GNOME's own (already rounded)
        #   apps are skipped, which keeps it light
    esac
}

installed=() skipped=() failed=() new_ones=() unsupported=()
for entry in "${EXTENSIONS[@]}"; do
    IFS='|' read -r key where id uuid name desc <<<"$entry"
    if [[ -d "$EXT_DIR/$uuid" ]]; then
        action="update"
    elif [[ "$MODE" == "all" ]] || [[ "$MODE" == "only" && "$ONLY_KEYS" == *",$key,"* ]]; then
        action="install"
    elif [[ "$MODE" == "only" || "$UPDATE_ONLY" == "1" || ! -t 0 ]]; then
        skipped+=("$name")
        continue
    elif [[ -n "$FOR" && "$where" != "both" && "$where" != "$FOR" ]]; then
        skipped+=("$name")
        continue
    else
        echo ""
        echo "   ↳ $name  [$(where_label "$where")]"
        echo "     $desc"
        read -rp "     👉 Install $name? (y/N): " choice
        if [[ ! "$choice" =~ ^[Yy]$ ]]; then
            skipped+=("$name")
            continue
        fi
        action="install"
    fi
    echo ""
    [[ "$action" == "update" ]] && echo "🔍 $name: checking for a new version..." || echo "📦 Installing $name..."
    rc=0
    install_extension "$id" "$uuid" "$name" || rc=$?
    if [[ "$rc" == "0" ]]; then
        configure "$key" "$uuid"
        installed+=("$name")
        [[ "$action" == "install" ]] && new_ones+=("$name")
    elif [[ "$rc" == "3" ]]; then
        unsupported+=("$name")
    else
        failed+=("$name")
    fi
done

echo ""
[[ ${#installed[@]} -gt 0 ]] && echo "✅ Ready, settings applied: $(IFS=,; echo "${installed[*]}" | sed 's/,/, /g')"
[[ ${#skipped[@]} -gt 0 ]] && echo "⏭️  Not installed: $(IFS=,; echo "${skipped[*]}" | sed 's/,/, /g') (run ./desktop-gnome/setup.sh to add them)"
[[ ${#unsupported[@]} -gt 0 ]] && echo "⚠️  No release for GNOME $SHELL_VER yet: $(IFS=,; echo "${unsupported[*]}" | sed 's/,/, /g')"
if [[ ${#new_ones[@]} -gt 0 ]]; then
    echo "ℹ️  Newly installed: $(IFS=,; echo "${new_ones[*]}" | sed 's/,/, /g'). On Wayland, log out and back in once to activate them."
fi
if [[ ${#failed[@]} -gt 0 ]]; then
    echo "⚠️  Failed: $(IFS=,; echo "${failed[*]}" | sed 's/,/, /g')"
    exit 1
fi
