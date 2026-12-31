# ⚡ neovim

**A PyCharm replacement for Python and Django, in the terminal.** A portable Neovim IDE built on LazyVim with the Monokai Pro theme and PyCharm's own shortcuts, for large projects on laptops and remote servers alike.

| | |
| :--- | :--- |
| **Where** | 💻🖥️ laptop & server (best on the server where your code lives, used from Ghostty on your laptop) |
| **Needs sudo** | No |
| **Installs to** | `~/.local/nvim/`, `~/.local/bin/{nvim,rg,fd,tree-sitter}`, `~/.config/nvim/`, plugins and tools in `~/.local/share/nvim/` |
| **Requires** | `git`, `curl`, `python3` and `python3-venv` (for Pyright, Ruff and debugpy) |

---

## ✨ Features

| Feature | Details |
| :--- | :--- |
| **PyCharm keymap** | PyCharm's "Default for GNOME" shortcuts: `Ctrl + B`, `Ctrl + Shift + N`, `Shift + F6`, `Alt + Enter`, `Shift + F9`… ([every shortcut](./docs/shortcuts.md)) |
| **Python & Django** | Pyright for go-to-definition, usages and call hierarchy; Ruff for linting and formatting; a ready-made **Django: Runserver** debug profile |
| **Fast search** | ripgrep and fd; finds files in Git-ignored folders too, but never in caches, virtualenvs or build output. Exact-text search by default, so `search_orders(` just works |
| **Git review** | Side-by-side diffs and file history with Diffview, refreshed automatically when files change outside Neovim (for example by an AI tool); the status bar shows the class › function you're in |
| **File tree** | Changed files in yellow, new files in green; `/` searches the tree by name and jumps to the best match |
| **Autosave** | Like PyCharm: files save 1 second after you stop typing; `Ctrl + S` formats and saves |
| **Browser preview** | Live Markdown and HTML preview, also over SSH through a tunnel ([how](./docs/browser-preview.md)) |
| **Clipboard over SSH** | Copies from Neovim on the server land in your laptop's clipboard (OSC 52) |
| **Debugger** | Breakpoints, stepping and expression evaluation with debugpy, on PyCharm's F-keys |
| **Fast** | Starts in under 200 ms; no Python provider, lazily loaded plugins |

## 🚀 Installation

```bash
./install.sh            # answer y to [neovim]
# or directly:
./neovim/setup.sh
```

What setup does:
1. Installs the latest official Neovim into `~/.local/nvim` (skipped when you already have the latest release). It's unpacked next to the old version and swapped in only after it runs, so a failed download never breaks Neovim.
2. Installs `ripgrep`, `fd` and the `tree-sitter` CLI into `~/.local/bin` if they're missing.
3. Deploys this config. Your existing `~/.config/nvim` is backed up first (as `nvim.bak.<date>`), but only if you edited it since box-init deployed it.
4. Syncs the plugins, rebuilds changed Treesitter parsers, and installs Pyright, Ruff, debugpy and hadolint via Mason (only missing or outdated ones). The detailed output goes to `~/.local/state/box-init/neovim-setup.log`.

For every shortcut to work, use **Ghostty** with the [ghostty](../ghostty) module on the machine you type on.

## 🔄 Updating

`./install.sh --update` runs this setup again. The config is always deployed again; downloads are checked first:
* **Neovim** is downloaded only when a newer release than yours is out (`✅ Neovim v0.13.0 is the latest release; no download needed.`).
* **Plugins and Treesitter parsers:** only the ones with new commits are fetched.
* **Mason tools** are installed only when missing or outdated.

Offline, your installed Neovim is kept and the config is still deployed. `--force` downloads Neovim again anyway.

Inside Neovim you can also update by hand: `:Lazy sync` for plugins, `:Mason` then `U` for Pyright, Ruff and the other tools.


## ⌨️ Most used shortcuts

Keys joined with `→` are pressed one after another: tap `Space`, release it, then the next key.

| Action | Shortcut |
| :--- | :--- |
| Find file / search text in project | `Ctrl + Shift + N` / `Ctrl + Shift + F` |
| Search text only in some files (type in the search box) | `listen -- -g *.conf` |
| Go to definition (on a definition: show usages) | `Ctrl + B` / `Ctrl + Click` |
| Navigate back / forward | `Shift + Alt + Left/Right` |
| Who calls this function | `Ctrl + Alt + H` |
| Recent files | `Ctrl + E` |
| Open / close the file tree | `Space` → `e` |
| Comment line / duplicate line | `Ctrl + /` / `Ctrl + D` |
| Undo / redo | `Ctrl + Z` / `Ctrl + Y` |
| Format & save | `Ctrl + S` |
| Quick fix / rename | `Alt + Enter` / `Shift + F6` |
| Copy to clipboard | `Ctrl + Shift + C` |
| Git diff: open / close | `Space` → `g` → `d` / `Space` → `g` → `q` |
| Git diff: hide / show the tree of changed files | `Space` → `b` |
| Terminal | `Alt + F12` |
| Debug / toggle breakpoint | `Shift + F9` / `Ctrl + F8` |
| Markdown / HTML preview in the browser | `Space` → `c` → `p` |

Text search matches exactly what you type, so `search_orders(` works; `Alt + R` in the search window switches to regular expressions. More filters (one folder, Python only, excluding tests) are in [Shortcuts → Search](./docs/shortcuts.md#search).

## 📚 More docs

* [**Shortcuts**](./docs/shortcuts.md): every shortcut, grouped by task.
* [**Browser preview**](./docs/browser-preview.md): Markdown/HTML preview and the SSH tunnel.
* [**Troubleshooting**](./docs/troubleshooting.md): fixes for common problems, and uninstalling.
