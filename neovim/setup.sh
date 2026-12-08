#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_DIR="$HOME/.local"
BIN_DIR="$LOCAL_DIR/bin"
NVIM_INSTALL_DIR="$LOCAL_DIR/nvim"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

mkdir -p "$BIN_DIR"
export PATH="$BIN_DIR:$PATH"

echo "==> Checking base prerequisites (curl, tar, gzip, git)..."
for cmd in curl tar gunzip git; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "❌ Error: '$cmd' is required. Please install it first."
        exit 1
    fi
done

ARCH="$(uname -m)"
if [[ "$ARCH" == "x86_64" ]]; then
    NVIM_ARCH="linux-x86_64"
    RG_ARCH="x86_64-unknown-linux-musl"
    FD_ARCH="x86_64-unknown-linux-musl"
    TS_ARCH="linux-x64"
elif [[ "$ARCH" == "aarch64" ]]; then
    NVIM_ARCH="linux-arm64"
    RG_ARCH="aarch64-unknown-linux-gnu"
    FD_ARCH="aarch64-unknown-linux-musl"
    TS_ARCH="linux-arm64"
else
    echo "❌ Unsupported architecture: $ARCH"
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# 1. Install Neovim binary (Rootless)
echo "==> Installing latest official Neovim binary into $NVIM_INSTALL_DIR..."
NVIM_URL="https://github.com/neovim/neovim/releases/latest/download/nvim-${NVIM_ARCH}.tar.gz"
curl -fsSL "$NVIM_URL" -o "$TMP_DIR/nvim.tar.gz"
rm -rf "$NVIM_INSTALL_DIR"
mkdir -p "$NVIM_INSTALL_DIR"
tar -xzf "$TMP_DIR/nvim.tar.gz" -C "$NVIM_INSTALL_DIR" --strip-components=1
ln -sf "$NVIM_INSTALL_DIR/bin/nvim" "$BIN_DIR/nvim"

# 2. Install ripgrep (rg) for Telescope live grep (Rootless)
if ! command -v rg >/dev/null 2>&1; then
    echo "==> Installing ripgrep (rg) into $BIN_DIR..."
    RG_URL=$(curl -fsSL https://api.github.com/repos/BurntSushi/ripgrep/releases/latest \
        | grep -oE "https://github.com/BurntSushi/ripgrep/releases/download/[^\"]+${RG_ARCH}\.tar\.gz" \
        | head -n 1 || true)
    if [[ -n "$RG_URL" ]]; then
        curl -fsSL "$RG_URL" -o "$TMP_DIR/rg.tar.gz"
        tar -xzf "$TMP_DIR/rg.tar.gz" -C "$TMP_DIR"
        find "$TMP_DIR" -name "rg" -type f -exec cp {} "$BIN_DIR/rg" \;
        chmod +x "$BIN_DIR/rg"
    fi
fi

# 3. Install fd for fast Telescope file search (Rootless)
if ! command -v fd >/dev/null 2>&1; then
    echo "==> Installing fd into $BIN_DIR..."
    FD_URL=$(curl -fsSL https://api.github.com/repos/sharkdp/fd/releases/latest \
        | grep -oE "https://github.com/sharkdp/fd/releases/download/[^\"]+${FD_ARCH}\.tar\.gz" \
        | head -n 1 || true)
    if [[ -n "$FD_URL" ]]; then
        curl -fsSL "$FD_URL" -o "$TMP_DIR/fd.tar.gz"
        tar -xzf "$TMP_DIR/fd.tar.gz" -C "$TMP_DIR"
        find "$TMP_DIR" -name "fd" -type f -exec cp {} "$BIN_DIR/fd" \;
        chmod +x "$BIN_DIR/fd"
    fi
fi

# 4. Install tree-sitter CLI binary for nvim-treesitter (Rootless)
if ! command -v tree-sitter >/dev/null 2>&1; then
    echo "==> Installing tree-sitter CLI into $BIN_DIR..."
    if curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-${TS_ARCH}.gz" -o "$TMP_DIR/ts.gz"; then
        gunzip -c "$TMP_DIR/ts.gz" > "$BIN_DIR/tree-sitter"
        chmod +x "$BIN_DIR/tree-sitter"
    fi
fi

# 5. Backup existing Neovim config if present
if [[ -d "$CONFIG_DIR" ]]; then
    BACKUP="${CONFIG_DIR}.bak.$(date +%Y%m%d-%H%M%S)"
    echo "📦 Backing up existing Neovim config to $BACKUP"
    mv "$CONFIG_DIR" "$BACKUP"
fi

# 6. Deploy modular LazyVim configuration
echo "==> Deploying LazyVim configuration to $CONFIG_DIR..."
mkdir -p "$CONFIG_DIR"
cp -r "$SCRIPT_DIR/config/"* "$CONFIG_DIR/"

# 7. Headless plugin & Mason tools sync (synchronous so installations aren't aborted)
# 7. Headless plugin & Mason tools sync
echo "==> Bootstrapping plugins via Lazy.nvim..."
"$BIN_DIR/nvim" --headless "+Lazy! sync" +qa || true

echo "==> Installing core LSP, linter, and debugger tools via Mason..."
"$BIN_DIR/nvim" --headless "+Lazy load mason.nvim" "+MasonInstall pyright ruff debugpy hadolint" +qa || true

echo ""
echo "✅ Neovim IDE setup complete!"
echo "   Binary: $BIN_DIR/nvim ($( "$BIN_DIR/nvim" --version | head -n 1 ))"
echo "   Config: $CONFIG_DIR"
echo "   Run 'nvim' to start."
