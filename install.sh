#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=========================================="
echo "   🚀 Setting up box-init environment"
echo "=========================================="

MODULES=("bash" "ble-sh" "vim" "neovim" "ghostty" "desktop-gnome" "clipboard" "shot" "lazydocker")

for mod in "${MODULES[@]}"; do
    echo ""
    read -rp "👉 Do you want to setup [$mod]? (y/N): " choice
    if [[ "$choice" =~ ^[Yy]$ ]]; then
        bash "$BASE_DIR/$mod/setup.sh"
    else
        echo "⏭️  Skipped $mod."
    fi
done

echo ""
echo "✅ Done! Please restart your terminal or run: source ~/.bashrc"
