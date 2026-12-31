# 🛠️ box-init

**Set up your laptop and servers the same way every time: one command, no `sudo`, everything optional.**

box-init is a modular installer for an Ubuntu developer workstation: a fast terminal, a PyCharm-style Neovim IDE, a better Bash, and a set of GNOME improvements. It works the same on a fresh laptop and on a shared server where you have no root access. It asks before installing anything, and installs only from official sources. Running it again later updates only what changed.

![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04%2B-E95420?logo=ubuntu&logoColor=white)
![Shell](https://img.shields.io/badge/shell-Bash%204%2B-4EAA25?logo=gnubash&logoColor=white)
![Rootless](https://img.shields.io/badge/sudo-not%20required-2ea44f)
![GNOME](https://img.shields.io/badge/GNOME-45%2B-4A86CF?logo=gnome&logoColor=white)

---

## ✨ Highlights

* **🔓 Rootless.** Everything goes into your home directory (`~/.local`, `~/.config`). It works on servers where you can't use `sudo`.
* **🧩 Modular and optional.** Nine modules, each asked y/N. Modules with several parts, like the GNOME extensions, ask about each part separately.
* **💻 / 🖥️ Laptop or server aware.** Every module is labeled *laptop only*, *server only* or *laptop & server*. `--laptop` and `--server` show only what fits the machine.
* **🔄 Smart updates.** `./install.sh --update` pulls the latest box-init and applies every module's config again, but downloads a binary, extension or plugin only when a newer version than the installed one is out. Offline, it keeps what you have and still applies the configs.
* **🛡️ Safe to re-run.** Existing configs are backed up before they're replaced, a failed download never leaves a broken install behind, and nothing is downloaded twice.
* **📦 Official sources only.** GitHub Releases, the GNOME Extensions website, and files shipped in this repo. No third-party mirrors, no `curl | sh`.

---

## 🚀 Quick start

```bash
git clone https://github.com/mohsen-mohseni/box-init.git ~/box-init
cd ~/box-init

./install.sh --laptop     # on your laptop (GNOME desktop)
./install.sh --server     # on a server or VM you reach over SSH
```

Answer **y** to the modules you want, then open a new terminal. Later, update everything with:

```bash
./install.sh --update
```

Want everything without questions? Add `-y`: `./install.sh --laptop -y`.

---

## 📦 Modules

| Module | Where | What you get |
| :--- | :--- | :--- |
| [**bash**](./bash) | 💻🖥️ both | Readable prompt, colored tools, handy aliases, and history that's large, deduplicated and shared between terminals |
| [**ble-sh**](./ble-sh) | 💻🖥️ both | Fish-style autosuggestions and syntax highlighting while you type in Bash |
| [**vim**](./vim) | 💻🖥️ both | Vim with the Molokai theme, a detailed status line and persistent undo; works offline |
| [**neovim**](./neovim) | 💻🖥️ both | A PyCharm replacement for Python/Django: PyCharm shortcuts, Pyright, Ruff, debugger, Git diff review, fast search, browser preview |
| [**ghostty**](./ghostty) | 💻 laptop | The Ghostty terminal with Monokai Pro, 100k-line scrollback, and keys freed for the Neovim shortcuts |
| [**desktop-gnome**](./desktop-gnome) | 💻 laptop | GNOME extensions, each asked separately:<br>↳ **Advanced Alt-Tab**: `Alt + Tab` per monitor<br>↳ **Vitals**: CPU, memory, temperature and network in the top bar ([what every reading means](./desktop-gnome/VITALS.md))<br>↳ **Search Light**: Spotlight-style search on `Super + F`<br>↳ **GSConnect**: Android phone notifications, shared clipboard, files<br>↳ **Blur my Shell**: frosted-glass top bar and dock<br>↳ **Rounded Window Corners** |
| [**clipboard**](./clipboard) | 💻 laptop | Clipboard history for every app, including Neovim and Ghostty over SSH (`Super + Shift + V`) |
| [**shot**](./shot) | 💻 laptop | `shot` sends your latest screenshot to the server and copies its path, ready to paste to Claude |
| [**lazydocker**](./lazydocker) | 💻🖥️ both | A full-screen Docker dashboard: containers, logs, stats and compose services |

**Typical picks**

| Machine | Modules |
| :--- | :--- |
| 💻 Laptop | `bash`, `ble-sh`, `ghostty`, `desktop-gnome`, `clipboard`, `shot`, `lazydocker` (plus `neovim` if you also edit locally) |
| 🖥️ Server / VM | `bash`, `ble-sh`, `vim`, `neovim` |

---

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
| Pyright, Ruff, debugpy, hadolint | Mason skips tools that are already installed |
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
* **When the pull fails:** if `git pull` can't fast-forward (local changes or a diverged branch), `--update` stops before running anything.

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
| `./desktop-gnome/setup.sh --list` | List the GNOME extensions with their keys and labels (see [desktop-gnome](./desktop-gnome) for more options) |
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
* **Optional terminal animations** on a laptop: `sudo apt install -y pipes-sh cava` (the [bash](./bash) module adds a `pipe` alias when they're installed).

No module needs `sudo` itself.

---

## 🧭 How it works

Every module is a folder with a `setup.sh` and a `README.md`. `install.sh` is a thin layer on top: it asks, and runs the module's `setup.sh`.

| Principle | What it means in practice |
| :--- | :--- |
| **Rootless** | Binaries go to `~/.local/bin` or `~/.local/<tool>`, configs to `~/.config` or your dotfiles, GNOME extensions to `~/.local/share/gnome-shell/extensions` |
| **Non-destructive** | An existing config is backed up with a timestamp (`*.bak.YYYYmmdd-HHMMSS`) before it's replaced. Your `~/.bashrc` only gets one `source` line appended |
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
| ghostty | `~/.config/ghostty/config` (and `~/.local/bin/ghostty` if it installs the app) |
| desktop-gnome, clipboard | `~/.local/share/gnome-shell/extensions/<uuid>/`, GNOME settings (`gsettings`) |
| shot | `~/.local/bin/shot`, `~/.config/shot/host` |
| lazydocker | `~/.local/bin/lazydocker` |

Each module's README has an **Uninstall** section.

---

## 🗂️ Repository layout

```
box-init/
├── install.sh            # the installer: prompts, --laptop/--server, -y, --update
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

## 📚 Documentation

| Topic | Document |
| :--- | :--- |
| Neovim: overview and the most-used shortcuts | [neovim/README.md](./neovim/README.md) |
| Neovim: every shortcut, grouped by task | [neovim/docs/shortcuts.md](./neovim/docs/shortcuts.md) |
| Neovim: Markdown/HTML preview and the SSH tunnel | [neovim/docs/browser-preview.md](./neovim/docs/browser-preview.md) |
| Neovim: troubleshooting, updating, uninstalling | [neovim/docs/troubleshooting.md](./neovim/docs/troubleshooting.md) |
| Ghostty: config and every useful shortcut | [ghostty/README.md](./ghostty/README.md) |
| GNOME extensions and their settings | [desktop-gnome/README.md](./desktop-gnome/README.md) |
| Vitals: what every reading in the menu means | [desktop-gnome/VITALS.md](./desktop-gnome/VITALS.md) |
| Clipboard history: usage and what gets recorded | [clipboard/README.md](./clipboard/README.md) |
| Screenshots to the server | [shot/README.md](./shot/README.md) |
| Docker dashboard keys | [lazydocker/README.md](./lazydocker/README.md) |
| Bash, ble.sh and Vim | [bash](./bash/README.md) · [ble-sh](./ble-sh/README.md) · [vim](./vim/README.md) |

---

## 🛠️ Troubleshooting

| Problem | Fix |
| :--- | :--- |
| `--update` says `git pull failed` | You have local changes or a diverged branch. Commit or stash them (`git stash`), then run again |
| You want a tool downloaded again even though it's up to date | `./install.sh --update --force <module>` |
| A GNOME extension doesn't appear after installing | Log out and back in once. Then see [desktop-gnome → Troubleshooting](./desktop-gnome/README.md#️-troubleshooting) |
| Neovim shortcuts don't work over SSH | Keys are handled by the terminal on your laptop: install the [ghostty](./ghostty) module there and restart Ghostty |
| `Couldn't check for a new … (offline?)` | No access to GitHub or extensions.gnome.org. The installed version is kept and the config was still applied; run it again when you're online to get updates |
| Anything else in Neovim | [neovim/docs/troubleshooting.md](./neovim/docs/troubleshooting.md) |
