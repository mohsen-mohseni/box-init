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
                                   module set up on this machine (no questions)
  ./install.sh --update neovim ... Pull, then re-run only these modules
  ./install.sh --update --laptop   Pull, then update only the modules for a laptop (or --server)
                                   Configs are always applied again; binaries, extensions and
                                   plugins are only downloaded when a new version is out
  --force                          Download again even when the installed version is the latest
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

# Every run applies the module's config again. Downloads are checked inside
# each setup.sh: a binary, extension or plugin is only downloaded when the
# installed version doesn't match the latest one (BOX_INIT_FORCE=1, from
# --force, downloads it anyway). Offline, the installed version is kept.
run_module() {
    local mod="$1"
    shift
    bash "$BASE_DIR/$mod/setup.sh" "$@"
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
        local remote="" rbranch=""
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
            remote="origin"
            rbranch="$branch"
        fi
        # Fetch first: a network problem only means no new box-init version, so
        # continue with the local copy (configs are still applied). A real
        # conflict (local changes, diverged branch) stops, to avoid surprises.
        local fetch_args=() merge_ref='@{u}'
        if [[ -n "$remote" ]]; then
            fetch_args=("$remote" "$rbranch")
            merge_ref="FETCH_HEAD"
        fi
        if ! git -C "$BASE_DIR" fetch --quiet "${fetch_args[@]}"; then
            echo "⚠️  Couldn't reach the box-init repository (offline?); updating with the local copy."
        elif ! git -C "$BASE_DIR" merge --ff-only --quiet "$merge_ref"; then
            echo "❌ Couldn't fast-forward box-init (local changes or a diverged branch). Fix it, then run again."
            echo "   See what's different with: git -C \"$BASE_DIR\" status"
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
    echo "==> Updating: ${selected[*]}"
    echo "    (configs are applied again; downloads only where a new version is out)"
    local failed=() mod
    for mod in "${selected[@]}"; do
        echo ""
        echo "------------------------------------------"
        echo "   🔄 $mod"
        echo "------------------------------------------"
        if ! run_module "$mod"; then
            failed+=("$mod")
        fi
    done

    echo ""
    if [[ ${#failed[@]} -gt 0 ]]; then
        echo "⚠️  Updated with errors in: ${failed[*]} (see the output above)."
        exit 1
    fi
    echo "✅ Updated: ${selected[*]}"
    echo "   Restart Neovim / Ghostty / your shell to pick up the changes."
}

ONLY=""
# Flags that can go anywhere: --force, -y / --yes
YES=0
args=()
for a in "$@"; do
    case "$a" in
        --force) export BOX_INIT_FORCE=1 ;;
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
        run_module "$mod"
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
