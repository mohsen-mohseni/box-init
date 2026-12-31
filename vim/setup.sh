#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VIM_DIR="$HOME/.vim"
VIMRC="$HOME/.vimrc"

echo "==> Setting up Vim configuration with Molokai colorscheme (Rootless)..."

mkdir -p "$VIM_DIR/colors" "$VIM_DIR/backup"

# Back up ~/.vimrc only if you changed it since box-init placed it
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/box-init"
HASH_FILE="$STATE/vimrc.sha"
mkdir -p "$STATE"
if [[ -f "$VIMRC" ]]; then
    current=$(sha256sum "$VIMRC" | cut -d' ' -f1)
    if [[ "$current" == "$(cat "$HASH_FILE" 2>/dev/null)" ]] || cmp -s "$VIMRC" "$SCRIPT_DIR/vimrc"; then
        echo "==> ~/.vimrc has no local changes; replacing it without a backup."
    else
        BACKUP="${VIMRC}.bak.$(date +%Y%m%d-%H%M%S)"
        echo "📦 ~/.vimrc has local changes: backing it up to $BACKUP"
        cp "$VIMRC" "$BACKUP"
    fi
fi

cp "$SCRIPT_DIR/vimrc" "$VIMRC"
sha256sum "$VIMRC" | cut -d' ' -f1 > "$HASH_FILE"
cp "$SCRIPT_DIR/colors/molokai.vim" "$VIM_DIR/colors/molokai.vim"

echo "✅ Vim configured successfully (~/.vimrc and ~/.vim/colors/molokai.vim)."
if ! command -v vim >/dev/null 2>&1; then
    echo "⚠️  Note: 'vim' binary is not installed yet. Install it via: sudo apt install -y vim"
fi
