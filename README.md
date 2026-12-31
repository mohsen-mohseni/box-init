# 🛠️ box-init

A modular, safe and idempotent collection of my development environment configs and tools for **Ubuntu**.
Built for quickly bootstrapping virtual machines (VMs) and fresh systems, with a focus on **running without `sudo` (rootless)** and using official sources and offline assets.

---

## 📋 Prerequisites

The scripts are written to work without `root` access and place files under `$HOME`, `~/.local` and `~/.config`.

### 1. Base prerequisites (present on most Ubuntu installs)
These tools are needed to download and extract files from official GitHub releases:
* `bash` (version 4.0 or newer)
* `curl`
* `tar` and `xz-utils`
* `git`

If you are on a bare VM and have `sudo` access, you can install them all at once:
```bash
sudo apt update && sudo apt install -y curl git tar xz-utils vim
```

### 2. Optional prerequisites (desktop environments only)
If you run this repo on a **laptop/desktop** (not a headless server/VM) and want the terminal animations:
```bash
sudo apt install -y pipes-sh cava
```

---

## 📦 Modules

| Module | Purpose | Install method & source | Needs `sudo` |
| :--- | :--- | :--- | :---: |
| [`bash/`](./bash) | Readable prompt, command highlighting, aliases and completions | Copied directly into `$HOME` | ❌ No |
| [`ble-sh/`](./ble-sh) | Command autosuggestions in Bash (ghost autosuggestion) | Binary downloaded from official **GitHub Releases** | ❌ No |
| [`vim/`](./vim) | Vim config with the **Molokai** theme and a custom status line | Theme and config files shipped with the module (offline) | ❌ No |
| [`neovim/`](./neovim) | LazyVim-based IDE for Python/Django with Monokai Pro, Git diff review and debugger | Official Neovim, `ripgrep`, `fd` and `tree-sitter` binaries from **GitHub Releases** into `~/.local/bin` | ❌ No |
| [`ghostty/`](./ghostty) | Fast Ghostty terminal with the Monokai Pro theme and 100k scrollback | Downloaded from official **GitHub Releases** into `~/.local/bin` | ❌ No |
| [`desktop-gnome/`](./desktop-gnome) | Dual-monitor Alt+Tab management (AATWS) | Installed directly from the official **GNOME Extensions API** | ❌ No |
| [`clipboard/`](./clipboard) | Clipboard history for every app on the laptop (Chrome, Ghostty, Neovim over SSH); `Super + Shift + V` | **Clipboard Indicator** extension from the official **GNOME Extensions API** | ❌ No |
| [`shot/`](./shot) | `shot` sends your latest laptop screenshot to the server and copies its path, ready to paste to Claude | Script copied into `~/.local/bin` (uses your SSH config) | ❌ No |
| [`lazydocker/`](./lazydocker) | Terminal dashboard for Docker: containers, logs, stats, compose services in one screen | Official binary from **GitHub Releases** into `~/.local/bin` | ❌ No |

---

## 🚀 Usage

```bash
git clone https://github.com/mohsen-mohseni/box-init.git ~/.box-init
cd ~/.box-init
chmod +x install.sh */setup.sh
./install.sh
```

`install.sh` asks for each module whether to set it up, so you can install only what you need.

### 🔄 Updating

```bash
./install.sh --update
```

Pulls the latest box-init, then re-runs the setup of every module already set up on this machine, with no questions. It finds them by what their setup created, so modules you set up by running their own `setup.sh` count too. On the laptop that's usually Ghostty, the clipboard, `shot` and so on; on a server, Bash and Neovim. Then restart Neovim, Ghostty or your shell.

* `./install.sh --update neovim ghostty` updates only these modules.
* If `git pull` can't fast-forward (local changes, or a diverged branch), nothing is run; fix that first.

Each module's README has its details. For Neovim, start with [`neovim/README.md`](./neovim/README.md); the full shortcut list is in [`neovim/docs/shortcuts.md`](./neovim/docs/shortcuts.md).
