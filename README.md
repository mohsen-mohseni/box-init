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

| Module | Where | Purpose | Install method & source |
| :--- | :--- | :--- | :--- |
| [`bash/`](./bash) | 💻🖥️ both | Readable prompt, command highlighting, aliases and completions | Copied directly into `$HOME` |
| [`ble-sh/`](./ble-sh) | 💻🖥️ both | Command autosuggestions in Bash (ghost autosuggestion) | Binary downloaded from official **GitHub Releases** |
| [`vim/`](./vim) | 💻🖥️ both | Vim config with the **Molokai** theme and a custom status line | Theme and config files shipped with the module (offline) |
| [`neovim/`](./neovim) | 💻🖥️ both | LazyVim-based IDE for Python/Django with Monokai Pro, Git diff review and debugger | Official Neovim, `ripgrep`, `fd` and `tree-sitter` binaries from **GitHub Releases** into `~/.local/bin` |
| [`ghostty/`](./ghostty) | 💻 laptop | Fast Ghostty terminal with the Monokai Pro theme and 100k scrollback | Downloaded from official **GitHub Releases** into `~/.local/bin` |
| [`desktop-gnome/`](./desktop-gnome) | 💻 laptop | Optional GNOME extensions, each asked separately:<br>↳ Advanced Alt-Tab: `Alt + Tab` per monitor<br>↳ Vitals: system monitor in the top bar<br>↳ Search Light: search box on `Super + F`<br>↳ GSConnect: Android phone integration<br>↳ Blur my Shell: frosted-glass top bar and dock<br>↳ Rounded Window Corners | Installed directly from the official **GNOME Extensions API** |
| [`clipboard/`](./clipboard) | 💻 laptop | Clipboard history for every app on the laptop (Chrome, Ghostty, Neovim over SSH); `Super + Shift + V` | **Clipboard Indicator** extension from the official **GNOME Extensions API** |
| [`shot/`](./shot) | 💻 laptop | `shot` sends your latest laptop screenshot to the server and copies its path, ready to paste to Claude | Script copied into `~/.local/bin` (uses your SSH config) |
| [`lazydocker/`](./lazydocker) | 💻🖥️ both | Terminal dashboard for Docker: containers, logs, stats, compose services in one screen | Official binary from **GitHub Releases** into `~/.local/bin` |

---

## 🚀 Usage

### 1. First time on a machine

```bash
git clone https://github.com/mohsen-mohseni/box-init.git ~/.box-init
cd ~/.box-init
./install.sh --laptop    # on your laptop
./install.sh --server    # on a server / VM
```

`install.sh` asks about each module (y/N), so you set up only what that machine needs. Every module is labeled with where it belongs: **💻 laptop only**, **🖥️ server only** or **💻🖥️ laptop & server** (see the *Where* column in the modules table above).

| Command | Asks about |
| :--- | :--- |
| `./install.sh --laptop` | Only modules for a laptop: 💻 laptop-only and 💻🖥️ both |
| `./install.sh --server` | Only modules for a server: 🖥️ server-only and 💻🖥️ both |
| `./install.sh` | Every module. It guesses the machine type (a graphical session means laptop) and warns before a module that doesn't fit. Over SSH the guess says "server" even on a laptop, so prefer the flags |

Modules with several parts, like `desktop-gnome`, aren't asked as one module: each part is asked directly, indented (`↳`) with its own label, and only the parts you pick are installed. `--laptop` / `--server` filter the parts too, so a part that doesn't fit the machine isn't asked.

Typical picks:

| Machine | Modules you usually want |
| :--- | :--- |
| Laptop (GNOME desktop) | `bash`, `ble-sh`, `ghostty`, `desktop-gnome`, `clipboard`, `shot`, `lazydocker` (plus `neovim` if you edit locally) |
| Server / VM over SSH | `bash`, `ble-sh`, `vim`, `neovim` |

When it finishes, open a new terminal (or run `source ~/.bashrc`).

### 2. Updating later

```bash
cd ~/.box-init
./install.sh --update
```

One command per machine, no questions:
1. Pulls the latest box-init (`git pull`).
2. Finds the modules set up on that machine (by what their setup created, so modules you set up by running their own `setup.sh` count too).
3. **Checks each one** and re-runs only the modules that need it:
   * box-init's files for the module changed (docs don't count), or
   * a new upstream version is out: Neovim, Neovim plugins, ble.sh, lazydocker, or the GNOME extensions you have installed.
4. Prints what it updated and what was already up to date. Then restart Neovim, Ghostty or your shell to use the changes.

```
==> Checking for updates: bash ble-sh neovim
   ✅ bash           up to date
   ⬆️  ble-sh         new version: ble-0.4.0-devel3-1.tar.xz → ble-0.4.0-devel3-2.tar.xz
   ⬆️  neovim         box-init's files for it changed; plugin updates for 3
```

The same check runs when you answer **y** to a module that's already set up in `./install.sh`: if nothing changed it says *up to date, nothing to do*; otherwise it says why and updates it. GNOME extensions are checked one by one too, so only the ones with a new version are downloaded again.

* What was installed is recorded in `~/.local/state/box-init/` after each successful setup. The first `--update` after this feature runs every module once, to create those records.
* Add `--force` to re-run modules even when they're up to date: `./install.sh --update --force`.
* Offline, the version check can't run: those modules are skipped with a warning, unless their files changed.

| Command | What it does |
| :--- | :--- |
| `./install.sh --laptop` / `--server` | Ask only about the modules for that kind of machine and set up the ones you pick |
| `./install.sh` | Ask about every module |
| `./install.sh --update` | Pull, then update the modules on this machine that need it |
| `./install.sh --update --laptop` / `--server` | Pull, then update only the modules for that kind of machine (skips the others, even if set up) |
| `./install.sh --update --force` | Pull, then re-run every module set up on this machine, even if up to date |
| `./install.sh --update neovim ghostty` | Pull, then check and update only these modules |
| `./<module>/setup.sh` | Set up or update one module by hand (for example `./neovim/setup.sh`) |
| `./install.sh --help` | Show these options |

If `git pull` can't fast-forward (you have local changes, or the branch diverged), `--update` stops before running anything; fix that first. If one module fails, the others still run, and the failed ones are listed at the end.

### 3. Module details

Each module has its own README. For Neovim, start with [`neovim/README.md`](./neovim/README.md); the full shortcut list is in [`neovim/docs/shortcuts.md`](./neovim/docs/shortcuts.md).
