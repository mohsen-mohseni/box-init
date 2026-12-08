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

---

## 🚀 Usage

```bash
git clone https://github.com/mohsen-mohseni/box-init.git ~/.box-init
cd ~/.box-init
chmod +x install.sh */setup.sh
./install.sh
```

`install.sh` asks for each module whether to set it up, so you can install only what you need.

---

## ⌨️ Neovim Shortcuts

The [`neovim/`](./neovim) module is built on [LazyVim](https://www.lazyvim.org/). The **Leader** key is `<Space>`.
Press `<Space>` and wait to get a [which-key](https://github.com/folke/which-key.nvim) popup listing every available mapping.

Shortcuts marked **custom** are defined in this repo (`neovim/config/lua/config/keymaps.lua` and `neovim/config/lua/plugins/`); the rest are LazyVim defaults.

### Code navigation

| Action | Shortcut | Source | PyCharm equivalent |
| :--- | :--- | :--- | :--- |
| Go to definition | `gd` | LazyVim | `Ctrl + B` |
| Go to definition with the mouse (on the definition itself: show usages) | `Ctrl + Left Click` | custom | `Ctrl + Click` |
| Find references | `gr` | LazyVim | `Alt + F7` |
| Incoming calls (who calls this?) | `Ctrl + Alt + H` or `<leader>ci` | custom | `Ctrl + Alt + H` |
| Outgoing calls (what does this call?) | `<leader>co` | custom | Call Hierarchy |
| Navigate back / forward | `Ctrl + Alt + Left/Right` | custom | `Ctrl + Alt + Left/Right` |
| Navigate back / forward (fallback) | `Alt + Left/Right` / `Shift + Left/Right` | custom | — |
| Navigate back / forward with the mouse | Mouse side buttons | custom | Mouse side buttons |
| Navigate back / forward (Vim native) | `Ctrl + o` / `Ctrl + i` | Neovim | — |

Every jump (`gd`, `gr`, picking a result from search or from the call hierarchy list) is recorded in Neovim's jump list, so you can drill down through several definitions and then walk back step by step with the shortcuts above.

> **Note:** on GNOME, `Ctrl + Alt + Left/Right` may switch workspaces before Neovim sees it. Use `Alt + Left/Right`, or remove that binding in GNOME keyboard settings.

### Search & files

| Action | Shortcut | Source | PyCharm equivalent |
| :--- | :--- | :--- | :--- |
| Find file in project | `Ctrl + Shift + E` or `<leader><space>` | custom / LazyVim | `Shift + Shift` |
| Search text in project (live grep) | `Ctrl + Shift + F` or `<leader>/` | custom / LazyVim | `Ctrl + Shift + F` |
| Symbols in current file | `<leader>ss` | LazyVim | `Ctrl + F12` |
| Symbols in whole project | `<leader>sS` | LazyVim | `Ctrl + Alt + Shift + N` |
| Toggle file tree (Neo-tree) | `<leader>e` | LazyVim | `Alt + 1` |

> **Note:** `Ctrl + Shift + <key>` only reaches Neovim in terminals that can tell it apart from `Ctrl + <key>`, such as Ghostty, kitty or WezTerm. The [`ghostty/`](./ghostty) config frees these two keys for Neovim. In other terminals, use the `<leader>` shortcuts.

### Python

| Action | Shortcut | Source | PyCharm equivalent |
| :--- | :--- | :--- | :--- |
| Select virtualenv (`.venv`, poetry, conda…) | `<leader>cv` | custom | Python Interpreter selector |

### Git (Diffview)

| Action | Shortcut | Source | PyCharm equivalent |
| :--- | :--- | :--- | :--- |
| Side-by-side diff of the working tree | `<leader>gd` | custom | `Ctrl + D` |
| History of the current file | `<leader>gh` | custom | Show File History |
| Commit history of the branch | `<leader>gH` | custom | Git Log |
| Close Diffview | `<leader>gq` | custom | — |

### Debugging (nvim-dap + debugpy)

| Action | Shortcut | Source | PyCharm equivalent |
| :--- | :--- | :--- | :--- |
| Toggle breakpoint | `F9` | custom | `Ctrl + F8` |
| Start / continue debugging | `<leader>dc` | LazyVim | `Shift + F9` |
| Step over | `F10` | custom | `F8` |
| Step into | `F11` | custom | `F7` |

A **Django: Runserver** launch profile (`manage.py runserver --noreload`) is preconfigured and shows up when you start debugging.

> **Note:** some terminals/desktops bind `F11` to fullscreen; unbind it there if step-into does not work.

### Terminal

| Action | Shortcut | Source | PyCharm equivalent |
| :--- | :--- | :--- | :--- |
| Toggle integrated terminal | `Ctrl + /` | LazyVim | `Alt + F12` |

See [`neovim/README.md`](./neovim/README.md) for installation details, updating and troubleshooting.
