#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_FILE="$HOME/.bashrc.devkit"
BASHRC="$HOME/.bashrc"

echo "==> Installing custom bash configuration (Rootless)..."

cp "$SCRIPT_DIR/bashrc.custom" "$TARGET_FILE"
echo "✅ Updated $TARGET_FILE"

if ! grep -Fq "source \"$TARGET_FILE\"" "$BASHRC" 2>/dev/null; then
    {
        echo ""
        echo "# Load box-init custom settings"
        echo "[ -f \"$TARGET_FILE\" ] && source \"$TARGET_FILE\""
    } >> "$BASHRC"
    echo "✅ Added source hook to $BASHRC"
else
    echo "✅ $BASHRC already loads it (nothing to add)"
fi
echo "   Open a new terminal (or run: source ~/.bashrc) to use the changes."
