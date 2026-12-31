#!/usr/bin/env bash
set -euo pipefail

# lazydocker: a terminal dashboard for Docker (containers, logs, stats,
# compose). Installs the official binary from GitHub Releases into
# ~/.local/bin (no sudo). Re-running downloads only when a new release is out.

LOCAL_BIN="$HOME/.local/bin"

case "$(uname -m)" in
    x86_64) ARCH="x86_64" ;;
    aarch64 | arm64) ARCH="arm64" ;;
    armv7l) ARCH="armv7" ;;
    *) echo "❌ Unsupported architecture: $(uname -m)"; exit 1 ;;
esac

echo "==> Looking up the latest lazydocker release..."
# The "latest" redirect needs no GitHub API (and has no rate limit)
TAG=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/jesseduffield/lazydocker/releases/latest 2>/dev/null \
    | sed -E 's#.*/tag/##; t; d' || true)
VERSION="${TAG#v}"

if [[ -z "$TAG" ]]; then
    if [[ -x "$LOCAL_BIN/lazydocker" ]]; then
        echo "⚠️  Couldn't check for a new lazydocker release (offline?); keeping the installed one."
    else
        echo "❌ Could not find the latest lazydocker release (GitHub unreachable?)."
        exit 1
    fi
elif [[ "${BOX_INIT_FORCE:-0}" != "1" ]] && [[ "$("$LOCAL_BIN/lazydocker" --version 2>/dev/null | sed -n 's/^Version: *//p' | head -n 1)" == "$VERSION" ]]; then
    echo "✅ lazydocker $VERSION is up to date; no download needed."
else
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT
    URL="https://github.com/jesseduffield/lazydocker/releases/download/${TAG}/lazydocker_${VERSION}_Linux_${ARCH}.tar.gz"
    echo "==> Downloading lazydocker $VERSION ($ARCH)..."
    if curl -fsSL "$URL" -o "$TMP_DIR/lazydocker.tar.gz" &&
        tar -xzf "$TMP_DIR/lazydocker.tar.gz" -C "$TMP_DIR" lazydocker &&
        "$TMP_DIR/lazydocker" --version >/dev/null 2>&1; then
        mkdir -p "$LOCAL_BIN"
        install -m 755 "$TMP_DIR/lazydocker" "$LOCAL_BIN/lazydocker"
        echo "✅ lazydocker $VERSION installed at $LOCAL_BIN/lazydocker"
    elif [[ -x "$LOCAL_BIN/lazydocker" ]]; then
        echo "⚠️  The download failed; keeping the installed lazydocker."
    else
        echo "❌ The lazydocker download failed."
        exit 1
    fi
fi

# lazydocker needs access to Docker; say so if this user doesn't have it
if ! command -v docker >/dev/null 2>&1; then
    echo "ℹ️  Docker isn't installed here, so lazydocker has nothing to show on this machine."
elif ! docker info >/dev/null 2>&1; then
    echo "ℹ️  This user can't reach Docker (not in the 'docker' group?), so lazydocker can't show containers here."
fi
