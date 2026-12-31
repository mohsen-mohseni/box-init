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
    # Unpack next to the old install and check it runs before swapping, so an
    # interrupted or failed download never leaves a broken Neovim behind.
    NVIM_NEW_DIR="$NVIM_INSTALL_DIR.new"
    rm -rf "$NVIM_NEW_DIR"
    mkdir -p "$NVIM_NEW_DIR"
    if curl -fsSL "$NVIM_URL" -o "$TMP_DIR/nvim.tar.gz" &&
        tar -xzf "$TMP_DIR/nvim.tar.gz" -C "$NVIM_NEW_DIR" --strip-components=1 &&
        "$NVIM_NEW_DIR/bin/nvim" --version >/dev/null 2>&1; then
        rm -rf "$NVIM_INSTALL_DIR"
        mv "$NVIM_NEW_DIR" "$NVIM_INSTALL_DIR"
    else
        rm -rf "$NVIM_NEW_DIR"
        if [[ -x "$NVIM_INSTALL_DIR/bin/nvim" ]]; then
            echo "⚠️  The Neovim download failed; keeping the installed ${NVIM_INSTALLED:-version}."
        else
            echo "❌ The Neovim download failed, and no Neovim is installed yet."
            exit 1
        fi
    fi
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

# Plugin, parser and tool installs are chatty; keep their output in a log file
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/box-init"
LOG="$LOG_DIR/neovim-setup.log"
mkdir -p "$LOG_DIR"
: > "$LOG"

# 5. Back up the existing config only if you changed it since box-init deployed
# it (a fingerprint of the deployed files is kept; lazy-lock.json and
# lazyvim.json are written by Neovim itself and don't count)
config_hash() {
    (cd "$1" && find . -type f ! -name lazy-lock.json ! -name lazyvim.json -print0 | sort -z | xargs -0 sha256sum | sha256sum | cut -c1-16)
}
HASH_FILE="$LOG_DIR/neovim-config.sha"
if [[ -d "$CONFIG_DIR" ]]; then
    if [[ -f "$HASH_FILE" && "$(config_hash "$CONFIG_DIR")" == "$(cat "$HASH_FILE")" ]] ||
        diff -rq --exclude=lazy-lock.json --exclude=lazyvim.json "$SCRIPT_DIR/config" "$CONFIG_DIR" >/dev/null 2>&1; then
        echo "==> Your config has no local changes; replacing it without a backup."
        rm -rf "$CONFIG_DIR"
    else
        BACKUP="${CONFIG_DIR}.bak.$(date +%Y%m%d-%H%M%S)"
        echo "📦 Your config has local changes: backing it up to $BACKUP"
        mv "$CONFIG_DIR" "$BACKUP"
    fi
fi

# 6. Deploy the LazyVim configuration (every run)
echo "==> Deploying LazyVim configuration to $CONFIG_DIR..."
mkdir -p "$CONFIG_DIR"
cp -r "$SCRIPT_DIR/config/"* "$CONFIG_DIR/"
config_hash "$CONFIG_DIR" > "$HASH_FILE"
echo "✅ Config deployed."

# 7. Plugins: lazy.nvim clones missing plugins and fetches only those with new
# commits. lazy doesn't treat a failed git fetch as an error, so success is
# judged from git's own "fatal:" messages in this step's output.
echo "==> Syncing plugins (only new commits are downloaded)..."
SYNC_LOG="$(mktemp)"
"$BIN_DIR/nvim" --headless "+lua (function()
  local ok = pcall(function() require('lazy').sync({ wait = true, show = false }) end)
  io.stdout:write('\nBOXINIT_SYNC=' .. (ok and 'ok' or 'error') .. '\n')
end)()" +qa >"$SYNC_LOG" 2>&1 || true
cat "$SYNC_LOG" >>"$LOG"
FAILED_PLUGINS=$(sed 's/\x1b\[[0-9;]*m//g' "$SYNC_LOG" | grep -E 'fatal:|error:' | sed -n 's/^\[\([^]]*\)\].*/\1/p' | sort -u | tr '\n' ' ' || true)
if ! grep -q "BOXINIT_SYNC=ok" "$SYNC_LOG"; then
    echo "⚠️  Plugin sync didn't finish; the installed plugins are kept. See $LOG"
elif [[ -n "$FAILED_PLUGINS" ]]; then
    echo "⚠️  Couldn't update these plugins (offline?): ${FAILED_PLUGINS% }. The installed versions are kept; see $LOG"
else
    echo "✅ Plugins up to date."
fi
rm -f "$SYNC_LOG"

# Lazy updates nvim-treesitter (and its queries) but quits before the parsers are
# rebuilt, so old parsers stay behind and Neovim shows "Query error ... Invalid
# node type / field name" popups. Rebuild them here and wait until done.
# Parsers without a revision file are reinstalled first (update() fails on them).
echo "==> Updating Treesitter parsers (only changed ones are rebuilt)..."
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
  local ok = pcall(function()
    if #missing > 0 then ts.install(missing, { force = true }):wait(600000) end
    ts.update():wait(600000)
  end)
  io.stdout:write('\nBOXINIT_TS=' .. (ok and 'ok' or 'error') .. '\n')
end)()" +qa 2>>"$LOG" | tee -a "$LOG" | grep -q "BOXINIT_TS=ok" && echo "✅ Parsers up to date." || echo "⚠️  The parser update didn't finish (offline?); the installed parsers are kept. See $LOG"

# 8. Mason tools: install the missing ones and update the outdated ones only
MASON_TOOLS="pyright ruff debugpy hadolint"
# Prints the tools that are missing or outdated, or "?" if the check failed
mason_needs() {
    local out
    out=$("$BIN_DIR/nvim" --headless "+lua (function()
      local ok, res = pcall(function()
        require('lazy').load({ plugins = { 'mason.nvim' } })
        local reg, done, refreshed = require('mason-registry'), false, false
        reg.refresh(function(success) done = true; refreshed = success ~= false end)
        vim.wait(60000, function() return done end)
        if not (done and refreshed) then error('registry refresh failed') end
        local need = {}
        for name in ('$MASON_TOOLS'):gmatch('%S+') do
          local p = reg.get_package(name)
          if not p:is_installed() then
            need[#need + 1] = name .. ':new'
          else
            local cur, latest = tostring(p:get_installed_version()), tostring(p:get_latest_version())
            if cur ~= latest then need[#need + 1] = name .. ':' .. cur .. '->' .. latest end
          end
        end
        return table.concat(need, ' ')
      end)
      io.stdout:write('\nBOXINIT_NEED=' .. (ok and ('ok ' .. res) or '?') .. '\n')
    end)()" +qa 2>>"$LOG" | sed -n 's/.*BOXINIT_NEED=//p' | tail -n 1 || true)
    echo "${out:-?}"
}

echo "==> Checking Mason tools ($MASON_TOOLS)..."
NEED=$(mason_needs)
if [[ "$NEED" == "?" ]]; then
    echo "⚠️  Couldn't check the Mason tools (offline?); the installed ones are kept. See $LOG"
elif [[ "$NEED" == "ok " || "$NEED" == "ok" ]]; then
    echo "✅ Mason tools up to date; no download needed."
else
    NEED="${NEED#ok }"
    echo "   Installing / updating: $NEED"
    NAMES=$(echo "$NEED" | tr ' ' '\n' | cut -d: -f1 | tr '\n' ' ')
    # shellcheck disable=SC2086
    "$BIN_DIR/nvim" --headless "+Lazy load mason.nvim" "+MasonInstall $NAMES" +qa >>"$LOG" 2>&1 || true
    # Verify instead of trusting the exit code
    AFTER=$(mason_needs)
    if [[ "$AFTER" == "ok " || "$AFTER" == "ok" ]]; then
        echo "✅ Mason tools installed."
    else
        echo "⚠️  Not all Mason tools could be installed (${AFTER#ok }); see $LOG"
    fi
fi

echo ""
echo "✅ Neovim IDE setup complete!"
echo "   Binary: $BIN_DIR/nvim ($( "$BIN_DIR/nvim" --version | head -n 1 ))"
echo "   Config: $CONFIG_DIR"
echo "   Log:    $LOG"
echo "   Run 'nvim' to start."
