#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Where each module belongs: laptop (a GNOME desktop), server (over SSH) or both
#   name | where | what it does
CATALOG=(
    "bash|both|Readable prompt, command highlighting, aliases, shared history"
    "ble-sh|both|Command autosuggestions while you type in Bash"
    "vim|both|Vim with the Molokai theme (handy on servers without Neovim)"
    "neovim|both|LazyVim IDE for Python/Django: search, Git diff review, debugger"
    "ghostty|laptop|Ghostty terminal with the Monokai Pro theme"
    "desktop-gnome|laptop|GNOME extensions, each asked separately"
    "clipboard|laptop|Clipboard history for every app (Super+Shift+V)"
    "shot|laptop|Send your latest screenshot to the server, path copied"
    "lazydocker|both|Terminal dashboard for Docker (wherever you can run Docker)"
)
# Modules with optional parts: install.sh asks about each part itself, using
# `setup.sh --list` (key|where|name|description) and then `setup.sh --only a,b`
MODULES_WITH_PARTS=("desktop-gnome")
SUBITEMS_desktop_gnome=(
    "Advanced Alt-Tab  Alt+Tab shows only the current monitor's windows"
    "Vitals            CPU, memory, temperature, network in the top bar"
    "Search Light      Spotlight-style search box (Super+F)"
    "GSConnect         Android phone: notifications, shared clipboard, files"
    "Blur my Shell     Frosted-glass top bar, dock and overview"
    "Rounded Corners   Rounded corners on every window"
)

MODULES=()
for entry in "${CATALOG[@]}"; do MODULES+=("${entry%%|*}"); done

usage() {
    cat <<'EOF'
Usage:
  ./install.sh                     Ask about every module (warns when one doesn't fit this machine)
  ./install.sh --laptop            Ask only about modules for a laptop (laptop-only and both)
  ./install.sh --server            Ask only about modules for a server (server-only and both)
  ./install.sh --laptop -y         Set up every laptop module and part without asking
                                   (-y / --yes answers yes to every question; without
                                   --laptop/--server it uses the detected machine type)
  ./install.sh --update            Pull the latest box-init, then re-run the setup of every
                                   module set up on this machine that needs it (no questions)
  ./install.sh --update neovim ... Pull, then re-run only these modules
  ./install.sh --update --laptop   Pull, then update only the modules for a laptop (or --server)
                                   (--update checks first and only re-runs modules whose
                                   box-init files or upstream versions changed)
  --force                          Re-run modules even if they're up to date
  ./install.sh --help              Show this help
EOF
}

# Is this module set up on this machine? (looks for what its setup.sh creates,
# so modules set up by running their own setup.sh count too)
is_installed() {
    local ext="$HOME/.local/share/gnome-shell/extensions"
    case "$1" in
        bash) [[ -f "$HOME/.bashrc.devkit" ]] ;;
        ble-sh) [[ -d "$HOME/.local/share/blesh" ]] ;;
        vim) [[ -f "$HOME/.vim/colors/molokai.vim" ]] ;;
        neovim) [[ -x "$HOME/.local/nvim/bin/nvim" && -d "${XDG_CONFIG_HOME:-$HOME/.config}/nvim" ]] ;;
        ghostty) [[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config" ]] ;;
        desktop-gnome)
            local uuid
            for uuid in advanced-alt-tab@G-dH.github.com Vitals@CoreCoding.com search-light@icedman.github.com \
                gsconnect@andyholmes.github.io blur-my-shell@aunetx rounded-window-corners@fxgn; do
                [[ -d "$ext/$uuid" ]] && return 0
            done
            return 1
            ;;
        clipboard) [[ -d "$ext/clipboard-indicator@tudmotu.com" ]] ;;
        shot) [[ -x "$HOME/.local/bin/shot" ]] ;;
        lazydocker) [[ -x "$HOME/.local/bin/lazydocker" ]] ;;
        *) return 1 ;;
    esac
}

# ------------------------------------------------------------
# Update check: does a module need to be set up again?
# ------------------------------------------------------------
# After a successful setup, box-init records two things per module in
# ~/.local/state/box-init/<module>:
#   1. a fingerprint of the module's files in this repo (docs not counted)
#   2. the upstream versions it installed (releases, extensions, plugins)
# A module needs an update when either one is different now.
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/box-init"

module_hash() {
    (cd "$BASE_DIR" && find "$1" -type f ! -name '*.md' -print0 | sort -z | xargs -0 sha256sum | sha256sum | cut -c1-16)
}

# Latest release tag of a GitHub repo (via the "latest" redirect: no API limit)
latest_tag() {
    curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest" 2>/dev/null | sed -E 's#.*/tag/##; t; d'
}

# Version of a GNOME extension on extensions.gnome.org for this GNOME version
ext_latest_version() {
    local ver
    ver=$(gnome-shell --version 2>/dev/null | awk '{print $3}' | cut -d. -f1)
    curl -fsSL "https://extensions.gnome.org/extension-info/?pk=$1&shell_version=$ver" 2>/dev/null |
        python3 -I -c 'import sys,json; print(json.load(sys.stdin).get("version",""))' 2>/dev/null
}

# upstream_versions <module> [quick]: one line naming the newest upstream
# versions, empty for modules that only copy files. Prints "?" if it couldn't
# check (offline). "quick" skips the slow Neovim plugin check (used to record
# the state right after a setup, when the plugins were just updated).
upstream_versions() {
    local mod="$1" quick="${2:-}" v out=""
    local ext="$HOME/.local/share/gnome-shell/extensions"
    case "$mod" in
        ble-sh)
            v=$(curl -fsSL https://api.github.com/repos/akinomyoga/ble.sh/releases/latest 2>/dev/null |
                grep -oE 'ble-[^"/]+\.tar\.xz' | head -n 1)
            [[ -z "$v" ]] && v=$(latest_tag akinomyoga/ble.sh)
            out="${v:-?}"
            ;;
        lazydocker)
            v=$(latest_tag jesseduffield/lazydocker)
            out="${v:-?}"
            ;;
        neovim)
            v=$(latest_tag neovim/neovim)
            out="nvim ${v:-?}"
            if [[ -z "$quick" && -x "$HOME/.local/nvim/bin/nvim" ]]; then
                # Ask lazy.nvim to fetch every plugin and count the ones with new commits
                local n
                n=$(timeout 180 "$HOME/.local/nvim/bin/nvim" --headless "+lua (function()
                  local ok = pcall(function() require('lazy.manage').check({ wait = true, show = false }) end)
                  local count = 0
                  for _, p in pairs(require('lazy.core.config').plugins) do
                    if p._ and p._.updates then count = count + 1 end
                  end
                  io.stdout:write('\\nBOXINIT_COUNT=' .. (ok and tostring(count) or '?') .. '\\n')
                end)()" +qa 2>&1 | sed -n 's/.*BOXINIT_COUNT=\([0-9?]*\).*/\1/p' | tail -n 1)
                if [[ "$n" == "?" || -z "$n" ]]; then
                    out+=", plugins ?"
                elif [[ "$n" -gt 0 ]]; then
                    out+=", plugin updates for $n"
                fi
            fi
            ;;
        clipboard)
            v=$(ext_latest_version 779)
            out="clipboard-indicator ${v:-?}"
            ;;
        desktop-gnome)
            local entry key where id uuid name desc
            while IFS='|' read -r key where id uuid name desc; do
                [[ -d "$ext/$uuid" ]] || continue
                v=$(ext_latest_version "$id")
                out+="$key ${v:-?} "
            done < <(bash "$BASE_DIR/desktop-gnome/setup.sh" --list-ids)
            out="${out% }"
            ;;
    esac
    echo "$out"
}

record_state() {
    mkdir -p "$STATE_DIR"
    printf '%s\n%s\n' "$(module_hash "$1")" "$(upstream_versions "$1" quick)" > "$STATE_DIR/$1"
}

# check_module <module>: prints why it needs an update and returns 0, or
# returns 1 when it's up to date (2 = couldn't check new versions)
check_module() {
    local mod="$1" state="$STATE_DIR/$1" old_hash="" old_up="" up reasons=()
    if [[ ! -f "$state" ]]; then
        echo "no update record yet (first run with update checks)"
        return 0
    fi
    { read -r old_hash; read -r old_up; } < "$state" || true
    [[ "$(module_hash "$mod")" != "$old_hash" ]] && reasons+=("box-init's files for it changed")
    up=$(upstream_versions "$mod")
    if [[ "$up" == *"?"* ]]; then
        if [[ ${#reasons[@]} -eq 0 ]]; then
            echo "couldn't check for new versions (offline?)"
            return 2
        fi
    elif [[ "${up%%, plugin*}" != "$old_up" ]]; then
        reasons+=("new version: ${old_up:-none} → ${up%%, plugin*}")
    fi
    [[ "$up" == *"plugin updates"* ]] && reasons+=("${up##*, }")
    if [[ ${#reasons[@]} -gt 0 ]]; then
        (IFS=';'; echo "${reasons[*]}" | sed 's/;/; /g')
        return 0
    fi
    return 1
}

run_module() {
    local mod="$1"
    shift
    bash "$BASE_DIR/$mod/setup.sh" "$@" && record_state "$mod"
}

# setup_with_check <module> [args]: for a module already set up, check first
# and only run its setup when something changed
setup_with_check() {
    local mod="$1" why rc=0
    shift
    if ! is_installed "$mod" || [[ "${FORCE:-0}" == "1" ]]; then
        run_module "$mod" "$@"
        return
    fi
    echo "🔍 Checking $mod for updates..."
    why=$(check_module "$mod") || rc=$?
    case "$rc" in
        0)
            echo "⬆️  $mod needs an update: $why"
            run_module "$mod" "$@"
            ;;
        1) echo "✅ $mod is up to date, nothing to do." ;;
        2) echo "⚠️  $mod: $why. Skipped; run again later, or with --force." ;;
    esac
}

# ------------------------------------------------------------
# --update: pull, then re-run the modules set up on this machine
# ------------------------------------------------------------
update() {
    local pull=true
    if [[ "${1:-}" == "--no-pull" ]]; then
        pull=false
        shift
    fi

    if $pull; then
        echo "==> Pulling the latest box-init..."
        local before after
        before="$(git -C "$BASE_DIR" rev-parse HEAD)"
        # Pull from the branch's upstream if it has one; otherwise from the same
        # branch on origin (no need for `git branch --set-upstream-to`)
        local pull_args=()
        if ! git -C "$BASE_DIR" rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
            local branch
            branch="$(git -C "$BASE_DIR" branch --show-current)"
            if [[ -z "$branch" ]]; then
                echo "❌ box-init is not on a branch (detached HEAD). Run: git -C \"$BASE_DIR\" checkout main"
                exit 1
            fi
            if ! git -C "$BASE_DIR" remote get-url origin >/dev/null 2>&1; then
                echo "❌ box-init has no 'origin' remote to pull from."
                exit 1
            fi
            pull_args=(origin "$branch")
        fi
        if ! git -C "$BASE_DIR" pull --ff-only "${pull_args[@]}"; then
            echo "❌ git pull failed (local changes or a diverged branch?). Fix it, then run again."
            exit 1
        fi
        after="$(git -C "$BASE_DIR" rev-parse HEAD)"
        # install.sh itself may have changed: continue with the new version
        if [[ "$before" != "$after" ]] && ! git -C "$BASE_DIR" diff --quiet "$before" "$after" -- install.sh; then
            exec bash "$BASE_DIR/install.sh" --update --no-pull "$@"
        fi
    fi

    # Arguments: module names, and/or --laptop / --server (only modules for that machine)
    local only="" names=() arg
    for arg in "$@"; do
        case "$arg" in
            --laptop | --server) only="${arg#--}" ;;
            -*)
                echo "❌ Unknown option for --update: $arg"
                usage
                exit 1
                ;;
            *) names+=("$arg") ;;
        esac
    done

    local selected=() not_fit=() mod
    if [[ ${#names[@]} -gt 0 ]]; then
        for mod in "${names[@]}"; do
            if [[ ! -f "$BASE_DIR/$mod/setup.sh" ]]; then
                echo "❌ Unknown module: $mod (modules: ${MODULES[*]})"
                exit 1
            fi
            selected+=("$mod")
        done
    else
        for mod in "${MODULES[@]}"; do
            is_installed "$mod" && selected+=("$mod")
        done
    fi
    if [[ -n "$only" ]]; then
        local keep=() entry where
        for mod in "${selected[@]}"; do
            for entry in "${CATALOG[@]}"; do
                [[ "${entry%%|*}" == "$mod" ]] || continue
                where="${entry#*|}"
                where="${where%%|*}"
                if [[ "$where" == "both" || "$where" == "$only" ]]; then
                    keep+=("$mod")
                else
                    not_fit+=("$mod")
                fi
            done
        done
        selected=("${keep[@]+"${keep[@]}"}")
        [[ ${#not_fit[@]} -gt 0 ]] && echo "⏭️  Not for a $only, not updated: ${not_fit[*]}"
    fi

    if [[ ${#selected[@]} -eq 0 ]]; then
        echo "ℹ️  No box-init module is set up on this machine yet. Run ./install.sh first."
        exit 0
    fi

    export BOX_INIT_UPDATE=1 # module setups: update what is installed, ask nothing
    echo "==> Checking for updates: ${selected[*]}"
    local failed=() updated=() current=() unchecked=() mod why rc
    for mod in "${selected[@]}"; do
        rc=0
        if [[ "${FORCE:-0}" == "1" ]]; then
            why="--force"
        else
            why=$(check_module "$mod") || rc=$?
        fi
        case "$rc" in
            1)
                printf '   ✅ %-14s up to date\n' "$mod"
                current+=("$mod")
                continue
                ;;
            2)
                printf '   ⚠️  %-14s %s\n' "$mod" "$why"
                unchecked+=("$mod")
                continue
                ;;
        esac
        printf '   ⬆️  %-14s %s\n' "$mod" "$why"
        updated+=("$mod")
    done

    for mod in "${updated[@]}"; do
        echo ""
        echo "------------------------------------------"
        echo "   🔄 $mod"
        echo "------------------------------------------"
        if ! run_module "$mod"; then
            failed+=("$mod")
        fi
    done

    echo ""
    [[ ${#current[@]} -gt 0 ]] && echo "✅ Already up to date: ${current[*]}"
    [[ ${#unchecked[@]} -gt 0 ]] && echo "⚠️  Couldn't check (offline?), not updated: ${unchecked[*]}. Run again later, or with --force."
    if [[ ${#failed[@]} -gt 0 ]]; then
        echo "⚠️  Updated with errors in: ${failed[*]} (see the output above)."
        exit 1
    fi
    if [[ ${#updated[@]} -eq 0 ]]; then
        echo "✅ Nothing to update."
        return
    fi
    echo "✅ Updated: ${updated[*]}"
    echo "   Restart Neovim / Ghostty / your shell to pick up the changes."
}

ONLY=""
# Flags that can go anywhere: --force, -y / --yes
export FORCE=0
YES=0
args=()
for a in "$@"; do
    case "$a" in
        --force) FORCE=1 ;;
        -y | --yes) YES=1 ;;
        *) args+=("$a") ;;
    esac
done
set -- "${args[@]+"${args[@]}"}"
case "${1:-}" in
    -h | --help)
        usage
        exit 0
        ;;
    --update)
        shift
        update "$@"
        exit 0
        ;;
    --laptop | --server)
        ONLY="${1#--}"
        ;;
    "") ;;
    *)
        echo "Unknown option: $1"
        usage
        exit 1
        ;;
esac

# Is this machine a laptop/desktop (graphical session) or a server?
# --laptop / --server say it explicitly (the check can't tell over SSH).
if [[ -n "$ONLY" ]]; then
    HERE="$ONLY"
elif [[ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}${XDG_CURRENT_DESKTOP:-}" ]]; then
    HERE="laptop"
else
    HERE="server"
fi

where_label() {
    case "$1" in
        laptop) echo "💻 laptop only" ;;
        server) echo "🖥️  server only" ;;
        both) echo "💻🖥️  laptop & server" ;;
    esac
}

echo "=========================================="
echo "   🚀 Setting up box-init environment"
echo "=========================================="
if [[ "$ONLY" == "laptop" ]]; then
    echo "   💻 Laptop setup (--laptop): only modules for a laptop."
elif [[ "$ONLY" == "server" ]]; then
    echo "   🖥️  Server setup (--server): only modules for a server."
elif [[ "$HERE" == "laptop" ]]; then
    echo "   This machine looks like a 💻 laptop/desktop (graphical session)."
    echo "   Tip: ./install.sh --laptop or --server asks only about the modules for that kind of machine."
else
    echo "   This machine looks like a 🖥️  server (no graphical session)."
    echo "   Tip: ./install.sh --laptop or --server asks only about the modules for that kind of machine."
fi
[[ "$YES" == "1" ]] && echo "   ✅ -y: answering yes to every question."

not_for_here=()

# ask <prompt>: y/N question; with -y the answer is yes without asking
ask() {
    local choice
    if [[ "$YES" == "1" ]]; then
        echo "$1 (y/N): y  (auto, -y)"
        return 0
    fi
    read -rp "$1 (y/N): " choice || choice=""
    [[ "$choice" =~ ^[Yy]$ ]]
}

# ask_parts <module>: ask about each part of the module (skipping parts that
# don't fit --laptop / --server), then set up only the chosen ones
ask_parts() {
    local mod="$1" key pwhere name pdesc chosen=()
    while IFS='|' read -r key pwhere name pdesc <&3; do
        [[ -z "$key" ]] && continue
        if [[ "$pwhere" != "both" && "$pwhere" != "${ONLY:-$HERE}" ]] && [[ -n "$ONLY" || "$YES" == "1" ]]; then
            not_for_here+=("$mod/$name")
            continue
        fi
        echo ""
        echo "   ↳ $name  [$(where_label "$pwhere")]"
        echo "     $pdesc"
        ask "     👉 Install $name?" && chosen+=("$key")
    done 3< <(bash "$BASE_DIR/$mod/setup.sh" --list)
    if [[ ${#chosen[@]} -eq 0 ]]; then
        echo "⏭️  Skipped $mod (nothing chosen)."
        return
    fi
    run_module "$mod" --only "$(IFS=,; echo "${chosen[*]}")"
}

for entry in "${CATALOG[@]}"; do
    IFS='|' read -r mod where desc <<<"$entry"
    if [[ -n "$ONLY" && "$where" != "both" && "$where" != "$ONLY" ]]; then
        not_for_here+=("$mod")
        continue
    fi
    # -y without --laptop / --server: don't auto-install what doesn't fit here
    if [[ "$YES" == "1" && -z "$ONLY" && "$where" != "both" && "$where" != "$HERE" ]]; then
        not_for_here+=("$mod")
        continue
    fi
    echo ""
    echo "📦 $mod  [$(where_label "$where")]"
    echo "   $desc"
    if [[ "$where" != "both" && "$where" != "$HERE" ]]; then
        echo "   ⚠️  Meant for a $where; this machine looks like a $HERE."
    fi
    if [[ " ${MODULES_WITH_PARTS[*]} " == *" $mod "* ]]; then
        ask_parts "$mod"
        continue
    fi
    if ask "👉 Set up [$mod]?"; then
        setup_with_check "$mod"
    else
        echo "⏭️  Skipped $mod."
    fi
done

echo ""
if [[ ${#not_for_here[@]} -gt 0 ]]; then
    echo "⏭️  Not asked (not for a ${ONLY:-$HERE}): ${not_for_here[*]}"
fi
echo "✅ Done! Please restart your terminal or run: source ~/.bashrc"
echo "   Later, update everything with: ./install.sh --update"
