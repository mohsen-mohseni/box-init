# ⚡ Neovim IDE Setup (PyCharm Replacement for Python & Django)

A portable **Neovim** setup built on **LazyVim** with the **Monokai Pro** theme, for large Python/Django projects on Linux machines and remote servers, **without `sudo`**. It uses the same shortcuts as PyCharm.

## ✨ Features
* **PyCharm keymap:** PyCharm's "Default for GNOME" shortcuts.
* **Python & Django:** Pyright for navigation, Ruff for linting and formatting, a ready-made Django debug profile.
* **Fast search:** ripgrep and fd, including Git-ignored folders but never caches or virtualenvs.
* **Git review:** side-by-side diffs and file history with Diffview; the class / function of the code you see stays pinned at the top.
* **Autosave:** like PyCharm; `Ctrl + S` formats and saves.
* **Browser preview:** live preview of Markdown and HTML files, also over SSH.
* **Rootless install:** everything goes into your home directory.

## 🚀 Installation

```bash
./setup.sh
```

Any existing `~/.config/nvim` is backed up first. On the first start of `nvim`, Mason installs Pyright, Ruff and debugpy (needs `python3` and `python3-venv`).

For all shortcuts to work, use **Ghostty** with the [`ghostty/`](../ghostty) config on the machine you type on.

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
| Git diff: show 10 more / fewer lines around changes | `+` / `-` |
| Terminal | `Alt + F12` |
| Debug / toggle breakpoint | `Shift + F9` / `Ctrl + F8` |
| Markdown / HTML preview in the browser | `Space` → `c` → `p` |

Text search matches exactly what you type, so `search_orders(` works; `Alt + R` in the search window switches to regular expressions. More filters (one folder, Python only, excluding tests) are in [Shortcuts → Search](./docs/shortcuts.md#search).

## 📚 More docs

* [**Shortcuts**](./docs/shortcuts.md): every shortcut, grouped by task.
* [**Browser preview**](./docs/browser-preview.md): Markdown/HTML preview and the SSH tunnel.
* [**Troubleshooting**](./docs/troubleshooting.md): fixes, updating and uninstalling.
