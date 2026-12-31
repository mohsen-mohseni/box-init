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
# Skip the download when the installed Neovim is already the latest release
NVIM_LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/neovim/neovim/releases/latest 2>/dev/null | sed -E 's#.*/tag/##; t; d' || true)
NVIM_INSTALLED=$("$NVIM_INSTALL_DIR/bin/nvim" --version 2>/dev/null | head -n 1 | awk '{print $2}' || true)
if [[ -z "$NVIM_LATEST" && -n "$NVIM_INSTALLED" ]]; then
    echo "⚠️  Couldn't check for a new Neovim release (offline?); keeping $NVIM_INSTALLED."
elif [[ -n "$NVIM_LATEST" && "$NVIM_LATEST" == "$NVIM_INSTALLED" && "${BOX_INIT_FORCE:-0}" != "1" ]]; then
    echo "✅ Neovim $NVIM_INSTALLED is the latest release; no download needed."
else
    echo "==> Installing latest official Neovim binary into $NVIM_INSTALL_DIR..."
    NVIM_URL="https://github.com/neovim/neovim/releases/latest/download/nvim-${NVIM_ARCH}.tar.gz"
    curl -fsSL "$NVIM_URL" -o "$TMP_DIR/nvim.tar.gz"
    # Unpack next to the old install and check it runs before swapping, so an
    # interrupted or failed download never leaves a broken Neovim behind.
    NVIM_NEW_DIR="$NVIM_INSTALL_DIR.new"
    rm -rf "$NVIM_NEW_DIR"
    mkdir -p "$NVIM_NEW_DIR"
    tar -xzf "$TMP_DIR/nvim.tar.gz" -C "$NVIM_NEW_DIR" --strip-components=1
    if ! "$NVIM_NEW_DIR/bin/nvim" --version >/dev/null 2>&1; then
        rm -rf "$NVIM_NEW_DIR"
        echo "❌ The downloaded Neovim doesn't run; the installed one was kept."
        exit 1
    fi
    rm -rf "$NVIM_INSTALL_DIR"
    mv "$NVIM_NEW_DIR" "$NVIM_INSTALL_DIR"
    ln -sf "$NVIM_INSTALL_DIR/bin/nvim" "$BIN_DIR/nvim"
fi

# Find a release asset URL on GitHub: try the API first, then fall back to the
# "latest" redirect (works when the API rate limit is hit).
# Usage: github_asset_url <owner/repo> <asset-name-prefix> <asset-suffix>
github_asset_url() {
    local repo="$1" prefix="$2" suffix="$3" url tag
    url=$(curl -fsSL "https://api.github.com/repos/${repo}/releases/latest" 2>/dev/null \
        | grep -oE "https://github.com/${repo}/releases/download/[^\"]+/${prefix}[^\"/]*${suffix}" \
        | head -n 1 || true)
    if [[ -z "$url" ]]; then
        tag=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/${repo}/releases/latest" 2>/dev/null \
            | sed -E 's#.*/tag/##' || true)
        [[ -n "$tag" && "$tag" != http* ]] && url="https://github.com/${repo}/releases/download/${tag}/${prefix}${tag}-${suffix}"
    fi
    echo "$url"
}

# Install a single binary from a GitHub release tarball into $BIN_DIR.
# Usage: install_from_release <binary> <owner/repo> <asset-name-prefix> <asset-suffix>
install_from_release() {
    local bin="$1" url
    url=$(github_asset_url "$2" "$3" "$4")
    if [[ -n "$url" ]] && curl -fsSL "$url" -o "$TMP_DIR/$bin.tar.gz"; then
        mkdir -p "$TMP_DIR/$bin"
        tar -xzf "$TMP_DIR/$bin.tar.gz" -C "$TMP_DIR/$bin"
        find "$TMP_DIR/$bin" -name "$bin" -type f -exec cp {} "$BIN_DIR/$bin" \;
        chmod +x "$BIN_DIR/$bin"
        echo "   ✅ $("$BIN_DIR/$bin" --version | head -n 1)"
    else
        echo "   ⚠️  Could not download $bin; Neovim will fall back to slower tools."
    fi
}

# 2. Install ripgrep (rg) for fast text search (Rootless)
if ! command -v rg >/dev/null 2>&1; then
    echo "==> Installing ripgrep (rg) into $BIN_DIR..."
    install_from_release rg BurntSushi/ripgrep "ripgrep-" "${RG_ARCH}.tar.gz"
else
    echo "==> ripgrep found: $(command -v rg)"
fi

# 3. Install fd for fast file search (Rootless)
if ! command -v fd >/dev/null 2>&1 && ! command -v fdfind >/dev/null 2>&1; then
    echo "==> Installing fd into $BIN_DIR..."
    install_from_release fd sharkdp/fd "fd-" "${FD_ARCH}.tar.gz"
else
    echo "==> fd found: $(command -v fd || command -v fdfind)"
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

# Lazy updates nvim-treesitter (and its queries) but quits before the parsers are
# rebuilt, so old parsers stay behind and Neovim shows "Query error ... Invalid
# node type / field name" popups. Rebuild them here and wait until done.
# Parsers without a revision file are reinstalled first (update() fails on them).
echo "==> Updating Treesitter parsers..."
"$BIN_DIR/nvim" --headless "+lua (function()
  require('lazy').load({ plugins = { 'nvim-treesitter' } })
  local ts, site = require('nvim-treesitter'), vim.fn.stdpath('data') .. '/site'
  local missing = {}
  for _, so in ipairs(vim.fn.glob(site .. '/parser/*.so', true, true)) do
    local lang = vim.fn.fnamemodify(so, ':t:r')
    if vim.fn.filereadable(site .. '/parser-info/' .. lang .. '.revision') == 0 then
      missing[#missing + 1] = lang
    end
  end
  if #missing > 0 then ts.install(missing, { force = true }):wait(600000) end
  ts.update():wait(600000)
end)()" +qa || true

echo "==> Installing core LSP, linter, and debugger tools via Mason..."
"$BIN_DIR/nvim" --headless "+Lazy load mason.nvim" "+MasonInstall pyright ruff debugpy hadolint" +qa || true

echo ""
echo "✅ Neovim IDE setup complete!"
echo "   Binary: $BIN_DIR/nvim ($( "$BIN_DIR/nvim" --version | head -n 1 ))"
echo "   Config: $CONFIG_DIR"
echo "   Run 'nvim' to start."
