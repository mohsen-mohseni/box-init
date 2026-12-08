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

The [`neovim/`](./neovim) module is built on [LazyVim](https://www.lazyvim.org/) and uses the same shortcuts as **PyCharm's "Default for GNOME" keymap** (with my customizations: `Ctrl + Y` / `Ctrl + Shift + Z` redo).
All mappings live in [`neovim/config/lua/config/keymaps.lua`](./neovim/config/lua/config/keymaps.lua).
The **Leader** key is `<Space>`; press it and wait for a popup listing every LazyVim mapping.

> **Terminal requirements:** `Ctrl + Shift + <key>`, `Ctrl + Alt + <digit>` and `Shift + Enter` only reach Neovim in terminals that support the kitty keyboard protocol, such as **Ghostty**, kitty or WezTerm (GNOME Terminal does not). The [`ghostty/`](./ghostty) config frees these keys for Neovim and moves Ghostty's own actions to `Ctrl + Alt + Shift + <same key>` (for example, new split below: `Ctrl + Alt + Shift + E`, search: `Ctrl + Alt + Shift + F`); every Ghostty action is also in its command palette, `Ctrl + Shift + P`. Install it on the machine you type on, not only on the server you SSH into.

### Navigation

| Action | Shortcut |
| :--- | :--- |
| Go to declaration, or show usages when on the declaration | `Ctrl + B` / `Ctrl + Click` |
| Go to implementation | `Ctrl + Alt + B` |
| Go to type declaration | `Ctrl + Shift + B` |
| Navigate back / forward | `Shift + Alt + Left/Right`, mouse back/forward buttons |
| Find usages | `Shift + Alt + 7` / `Ctrl + Alt + 7` |
| Call hierarchy (incoming calls) | `Ctrl + Alt + H` (also `<leader>ci`; outgoing: `<leader>cO`) |
| Quick documentation / parameter info | `Ctrl + Q` / `Ctrl + P` |
| Next / previous error | `F2` / `Shift + F2` |
| Next / previous occurrence in results | `Shift + Alt + Down/Up` |
| Go to line | `Ctrl + G` |

### Search

| Action | Shortcut |
| :--- | :--- |
| Go to file | `Ctrl + Shift + N` (also `<leader><space>`) |
| Go to class / symbol | `Ctrl + N` / `Ctrl + Shift + Alt + N` |
| File structure | `Ctrl + F12` |
| Find action | `Ctrl + Shift + A` |
| Recent files / recent locations | `Ctrl + E` / `Ctrl + Shift + E` |
| Find / replace in file | `Ctrl + F` / `Ctrl + R` |
| Find next / previous | `F3` / `Shift + F3` |
| Find / replace in project | `Ctrl + Shift + F` / `Ctrl + Shift + R` (also `<leader>/`) |

### Editing

| Action | Shortcut |
| :--- | :--- |
| Undo | `Ctrl + Z` / `Alt + Backspace` |
| Redo | `Ctrl + Y` / `Ctrl + Shift + Z` / `Shift + Alt + Backspace` |
| Save all | `Ctrl + S` |
| Comment line / selection | `Ctrl + /` |
| Duplicate line / selection | `Ctrl + D` |
| Join lines / start new line | `Ctrl + Shift + J` / `Shift + Enter` |
| Show context actions (quick fix) | `Alt + Enter` |
| Rename | `Shift + F6` |
| Reformat code / optimize imports | `Ctrl + Alt + L` / `Ctrl + Alt + O` |

### Tabs & tool windows

| Action | Shortcut |
| :--- | :--- |
| Previous / next tab | `Alt + Left/Right` |
| Close tab | `Ctrl + F4` |
| Project tree / reveal current file | `Alt + 1` / `Shift + Alt + 1` or `Alt + F1` |
| Terminal | `Alt + F12` |
| Debug / Problems / Git (lazygit) | `Alt + 5` / `Alt + 6` / `Alt + 9` |
| Select Python virtualenv | `<leader>cv` |

### Run & debug (nvim-dap + debugpy)

| Action | Shortcut |
| :--- | :--- |
| Run current file | `Shift + F10` |
| Debug (start) / resume | `Shift + F9` / `F9` |
| Toggle breakpoint | `Ctrl + F8` |
| Step over / into / out | `F8` / `F7` / `Shift + F8` |
| Run to cursor | `Shift + Alt + 9` |
| Evaluate expression | `Shift + Alt + 8` |
| Stop | `Ctrl + F2` |

A **Django: Runserver** debug profile (`manage.py runserver --noreload`) is preconfigured.

### Git diff review (Diffview)

| Action | Shortcut |
| :--- | :--- |
| Side-by-side diff of the working tree | `<leader>gd` |
| History of the current file / branch | `<leader>gh` / `<leader>gH` |
| Close Diffview | `<leader>gq` |

### Not available

* **`Shift + Shift`** (Search Everywhere): terminals never send a lone `Shift` press. Use `Ctrl + Shift + N` or `<leader><space>`.
* **Multiple carets** (`Ctrl + Shift + Up/Down`, `Alt + J`): Neovim has no built-in multi-cursor.
* **`Ctrl + W`** (extend selection): kept as Vim's window prefix. Use `Ctrl + Space` (treesitter selection).
* **`Ctrl + Shift + Q`** (switch case): Ghostty quits on this key. Use Vim's `~` / `gu` / `gU`.
* **`Ctrl + = / -`** (fold): kept for terminal zoom. Use Vim's `zo` / `zc` / `zR` / `zM`.

See [`neovim/README.md`](./neovim/README.md) for installation details, updating and troubleshooting.
