#!/usr/bin/env bash
set -euo pipefail

# lazydocker: a terminal dashboard for Docker (containers, logs, stats,
# compose). Installs the official binary from GitHub Releases into
# ~/.local/bin (no sudo). Re-running updates it to the latest release.

LOCAL_BIN="$HOME/.local/bin"

case "$(uname -m)" in
    x86_64) ARCH="x86_64" ;;
    aarch64 | arm64) ARCH="arm64" ;;
    armv7l) ARCH="armv7" ;;
    *) echo "❌ Unsupported architecture: $(uname -m)"; exit 1 ;;
esac

echo "==> Looking up the latest lazydocker release..."
TAG=$(curl -fsSL https://api.github.com/repos/jesseduffield/lazydocker/releases/latest \
    | grep -oE '"tag_name":\s*"[^"]+"' | cut -d'"' -f4)
if [[ -z "$TAG" ]]; then
    echo "❌ Could not find the latest lazydocker release (GitHub API unreachable?)."
    exit 1
fi
VERSION="${TAG#v}"

if command -v lazydocker >/dev/null 2>&1 && lazydocker --version 2>/dev/null | grep -q "Version: $VERSION"; then
    echo "ℹ️  lazydocker $VERSION is already installed."
else
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT
    URL="https://github.com/jesseduffield/lazydocker/releases/download/${TAG}/lazydocker_${VERSION}_Linux_${ARCH}.tar.gz"
    echo "==> Downloading lazydocker $VERSION ($ARCH)..."
    curl -fsSL "$URL" -o "$TMP_DIR/lazydocker.tar.gz"
    tar -xzf "$TMP_DIR/lazydocker.tar.gz" -C "$TMP_DIR" lazydocker
    mkdir -p "$LOCAL_BIN"
    install -m 755 "$TMP_DIR/lazydocker" "$LOCAL_BIN/lazydocker"
    echo "✅ lazydocker $VERSION installed at $LOCAL_BIN/lazydocker"
fi

# lazydocker needs access to Docker; say so if this user doesn't have it
if ! command -v docker >/dev/null 2>&1; then
    echo "ℹ️  Docker isn't installed here, so lazydocker has nothing to show on this machine."
elif ! docker info >/dev/null 2>&1; then
    echo "ℹ️  This user can't reach Docker (not in the 'docker' group?), so lazydocker can't show containers here."
fi
