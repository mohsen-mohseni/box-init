#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VIM_DIR="$HOME/.vim"
VIMRC="$HOME/.vimrc"

echo "==> Setting up Vim configuration with Molokai colorscheme (Rootless)..."

mkdir -p "$VIM_DIR/colors" "$VIM_DIR/backup"

if [[ -f "$VIMRC" ]]; then
    BACKUP="${VIMRC}.bak.$(date +%Y%m%d-%H%M%S)"
    echo "📦 Backing up existing ~/.vimrc to $BACKUP"
    cp "$VIMRC" "$BACKUP"
fi

cp "$SCRIPT_DIR/vimrc" "$VIMRC"
cp "$SCRIPT_DIR/colors/molokai.vim" "$VIM_DIR/colors/molokai.vim"

echo "✅ Vim configured successfully (~/.vimrc and ~/.vim/colors/molokai.vim)."
if ! command -v vim >/dev/null 2>&1; then
    echo "⚠️  Note: 'vim' binary is not installed yet. Install it via: sudo apt install -y vim"
fi
