# 📘 box-init user guide

[← README](../README.md)

The complete guide: how installing and updating work, every command, what each module changes on your machine, and fixes for common problems.

**Contents:** [Installing](#-installing) · [Keeping it up to date](#-keeping-it-up-to-date) · [Command reference](#-command-reference) · [Requirements](#-requirements) · [How it works](#-how-it-works) · [Repository layout](#️-repository-layout) · [Troubleshooting](#️-troubleshooting)

## 📥 Installing

```bash
./install.sh --laptop
```

Each module is shown with its label and a one-line description, then asked y/N:

```
==========================================
   🚀 Setting up box-init environment
==========================================
   💻 Laptop setup (--laptop): only modules for a laptop.

📦 neovim  [💻🖥️  laptop & server]
   LazyVim IDE for Python/Django: search, Git diff review, debugger
👉 Set up [neovim]? (y/N): y

📦 desktop-gnome  [💻 laptop only]
   GNOME extensions, each asked separately

   ↳ Vitals  [💻 laptop only]
     CPU, memory, temperature and network speed in the top bar
     👉 Install Vitals? (y/N): y
   …
```

**Typical picks**

| Machine | Modules |
| :--- | :--- |
| 💻 Laptop | `bash`, `ble-sh`, `ghostty`, `desktop-gnome`, `clipboard`, `shot`, `lazydocker` (plus `neovim` if you also edit locally) |
| 🖥️ Server / VM | `bash`, `ble-sh`, `vim`, `neovim` |

### Choosing what's asked

| Command | Asks about |
| :--- | :--- |
| `./install.sh --laptop` | Modules and parts for a laptop: 💻 laptop-only and 💻🖥️ both |
| `./install.sh --server` | Modules and parts for a server: 🖥️ server-only and 💻🖥️ both. It lists what it left out at the end |
| `./install.sh` | Every module. It guesses the machine type (a graphical session means laptop) and warns before a module that doesn't fit. Over SSH it guesses "server" even on a laptop, so prefer the flags |

### Answering yes to everything

| Command | Result |
| :--- | :--- |
| `./install.sh --laptop -y` | Sets up every laptop module and every extension, without a single question |
| `./install.sh --server -y` | Sets up every server module |
| `./install.sh -y` | Sets up everything that fits the detected machine type (modules that don't fit are left out, not forced) |

`-y` and `--yes` mean the same.

### Running it again

Answering **y** to a module that's already set up is always safe. Its config is applied again, and anything it downloads is first compared with the installed version: `✅ lazydocker 0.25.2 is up to date; no download needed.`

When it's done, open a new terminal (or run `source ~/.bashrc`). Modules that install GNOME extensions need **one log out and log back in**: on Wayland, GNOME only loads new extensions at login.

---

## 🔄 Keeping it up to date

```bash
cd ~/box-init
./install.sh --update
```

One command per machine, no questions:

1. **Pulls** the latest box-init (`git pull`; works without an upstream branch set).
2. **Finds** the modules set up on this machine, by what their setup created, so modules you set up with their own `setup.sh` count too.
3. **Runs each module's setup again:**
   * **Configs are always applied**, so a changed setting in box-init always reaches the machine.
   * **Downloads are checked first:** each binary, extension or plugin is compared with the installed version and downloaded only when they differ.
   * **Offline,** the installed versions are kept and the configs are still applied.
4. **Reports** what it updated, and lists any module that failed.

| What's downloaded | How it's checked |
| :--- | :--- |
| Neovim | Installed `nvim --version` against the latest GitHub release |
| Neovim plugins, Treesitter parsers | lazy.nvim and nvim-treesitter fetch only plugins and parsers with new commits |
| Pyright, Ruff, debugpy, hadolint | Installed version against the Mason registry; only missing or outdated tools are installed |
| ble.sh | The installed release file name against the latest release |
| lazydocker | `lazydocker --version` against the latest release |
| GNOME extensions, Clipboard Indicator | The installed extension version against extensions.gnome.org |
| ripgrep, fd, tree-sitter CLI | Installed only when missing |

```
   🔄 lazydocker
==> Looking up the latest lazydocker release...
✅ lazydocker 0.25.2 is up to date; no download needed.

   🔄 desktop-gnome
✅ Vitals is up to date (version 86); no download needed.
==> Downloading Blur my Shell 80 → version 81 for GNOME 50...
```

* **Download again anyway:** add `--force`, for example `./install.sh --update --force lazydocker`.
* **When a setup fails:** the other modules still run, and the failed ones are listed at the end.
* **Offline, or GitHub unreachable:** `--update` warns and continues with the box-init version you already have, so configs are still applied.
* **Local changes or a diverged branch:** `--update` stops before running anything, so you never get a mix of versions. `git status` shows what's different.

---

## 📖 Command reference

| Command | What it does |
| :--- | :--- |
| `./install.sh --laptop` | Ask about the modules for a laptop and set up the ones you pick |
| `./install.sh --server` | Ask about the modules for a server and set up the ones you pick |
| `./install.sh` | Ask about every module (with a warning before modules that don't fit this machine) |
| `./install.sh --laptop -y` | Set up every laptop module without asking (`--server -y` for a server) |
| `./install.sh --update` | Pull, then re-apply the config of every module set up here and download only what has a new version |
| `./install.sh --update --laptop` | The same, limited to laptop modules (`--server` for server modules) |
| `./install.sh --update neovim ghostty` | Pull, then check and update only these modules |
| `./install.sh --update --force` | The same, but download everything again even when the installed version is the latest |
| `./<module>/setup.sh` | Set up or update one module directly, for example `./neovim/setup.sh` |
| `./desktop-gnome/setup.sh --list` | List the GNOME extensions with their keys and labels (see [desktop-gnome](../desktop-gnome) for more options) |
| `./install.sh --help` | Show all options |

---

## 📋 Requirements

* **Ubuntu** 22.04 or newer (other Debian-based distributions usually work too).
* **`bash` 4+, `curl`, `git`, `tar`, `xz-utils`**: present on almost every Ubuntu install. On a bare VM with `sudo`:
  ```bash
  sudo apt update && sudo apt install -y curl git tar xz-utils vim
  ```
* **For `neovim`:** `python3` and `python3-venv`, so Mason can install Pyright, Ruff and debugpy.
* **For the laptop modules:** a GNOME desktop session (GNOME 45 or newer for the extensions).
* **Optional terminal animations** on a laptop: `sudo apt install -y pipes-sh cava` (the [bash](../bash) module adds a `pipe` alias when they're installed).

No module needs `sudo` itself.

---

## 🧭 How it works

Every module is a folder with a `setup.sh` and a `README.md`. `install.sh` is a thin layer on top: it asks, and runs the module's `setup.sh`.

| Principle | What it means in practice |
| :--- | :--- |
| **Rootless** | Binaries go to `~/.local/bin` or `~/.local/<tool>`, configs to `~/.config` or your dotfiles, GNOME extensions to `~/.local/share/gnome-shell/extensions` |
| **Non-destructive** | A config you edited yourself is backed up with a timestamp (`*.bak.YYYYmmdd-HHMMSS`) before it's replaced; untouched configs are simply replaced, so backups don't pile up. Your `~/.bashrc` only gets one `source` line appended |
| **Atomic where it matters** | Neovim is unpacked next to the old version and only swapped in after it runs |
| **Idempotent** | Re-running a setup is always safe: configs are applied again, and nothing is downloaded when the installed version is already the latest |
| **Official sources** | GitHub Releases, extensions.gnome.org, and files shipped in this repo (for example the Molokai theme, so `vim` works offline) |

### Where things are installed

| Module | Files it creates or changes |
| :--- | :--- |
| bash | `~/.bashrc.devkit`, one `source` line in `~/.bashrc`, history in `~/.local/state/bash/history`, `git config --global color.ui auto` |
| ble-sh | `~/.local/share/blesh/`, one line in `~/.blerc` |
| vim | `~/.vimrc`, `~/.vim/colors/molokai.vim`, `~/.vim/backup/` |
| neovim | `~/.local/nvim/`, `~/.local/bin/{nvim,rg,fd,tree-sitter}`, `~/.config/nvim/`, plugins and tools in `~/.local/share/nvim/` |
| ghostty | `~/.config/ghostty/config` |
| desktop-gnome, clipboard | `~/.local/share/gnome-shell/extensions/<uuid>/`, GNOME settings (`gsettings`) |
| shot | `~/.local/bin/shot`, `~/.config/shot/host` |
| lazydocker | `~/.local/bin/lazydocker` |
| vim, ghostty, neovim | `~/.local/state/box-init/*.sha` (fingerprints of the deployed configs, to back up only configs you edited) and `neovim-setup.log` |

Each module's README has an **Uninstall** section.

---

## 🗂️ Repository layout

```
box-init/
├── install.sh            # the installer: prompts, --laptop/--server, -y, --update
├── docs/guide.md         # this guide
├── bash/                 # bashrc.custom → ~/.bashrc.devkit
├── ble-sh/
├── vim/                  # vimrc + colors/molokai.vim (offline)
├── neovim/
│   ├── config/           # the LazyVim config → ~/.config/nvim
│   └── docs/             # shortcuts, browser preview, troubleshooting
├── ghostty/              # config.ghostty
├── desktop-gnome/        # GNOME extensions + VITALS.md
├── clipboard/
├── shot/                 # the shot script
└── lazydocker/
```

---

## 🛠️ Troubleshooting

| Problem | Fix |
| :--- | :--- |
| `--update` says `Couldn't fast-forward box-init` | You have local changes or a diverged branch. Commit or stash them (`git stash`), then run again |
| You want a tool downloaded again even though it's up to date | `./install.sh --update --force <module>` |
| A GNOME extension doesn't appear after installing | Log out and back in once. Then see [desktop-gnome → Troubleshooting](../desktop-gnome/README.md#️-troubleshooting) |
| Neovim shortcuts don't work over SSH | Keys are handled by the terminal on your laptop: install the [ghostty](../ghostty) module there and restart Ghostty |
| `Couldn't check for a new … (offline?)` | No access to GitHub or extensions.gnome.org. The installed version is kept and the config was still applied; run it again when you're online to get updates |
| Anything else in Neovim | [neovim/docs/troubleshooting.md](../neovim/docs/troubleshooting.md) |
