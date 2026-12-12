# ⚡ Neovim IDE Setup (PyCharm Replacement for Python & Django)

A complete, portable **Neovim** configuration built on **LazyVim** with the **Monokai Pro** theme, made for large Python/Django projects on Linux machines and remote servers, **without `sudo`**.

---

## ✨ Key features
* **Fully isolated (rootless) install:** the official Neovim binary plus `ripgrep`, `fd` and `tree-sitter` go into `~/.local/bin` (skipped when already installed).
* **Fast search tools, checked once at startup:** text search uses **ripgrep** and file search uses **fd**; both skip `.gitignore`d files such as `.venv`. If one is missing, Neovim falls back automatically (`git grep` or `grep` for text, `rg` or `find` for files) and shows a one-time warning.
* **PyCharm keymap:** the same shortcuts as PyCharm's "Default for GNOME" keymap (see **Shortcuts** below).
* **Python & Django code intelligence:** **Pyright** for semantic navigation and **Ruff** for very fast linting and formatting.
* **Call hierarchy:** see which functions call the one under the cursor (`Ctrl + Alt + H`), useful in service-layer architectures.
* **Git review:** full-screen side-by-side diffs and commit history with **Diffview.nvim**.
* **Markdown & HTML preview in the browser (like PyCharm):** `Space` → `c` → `p` opens a preview of the current `.md` or `.html` file. Markdown previews update live as you type; for HTML, refresh the browser after saving. See [Browser preview over SSH](#-browser-preview-over-ssh) for the one-time setup.
* **Autosave (like PyCharm):** files save 1 second after you stop editing in normal mode, when you switch files, and when the terminal loses focus. Autosave doesn't reformat your code; `Ctrl + S` formats and saves.
* **Integrated Django debugger:** a ready-made `manage.py runserver --noreload` profile using **nvim-dap** and **debugpy**.

---

## 🚀 Installation

```bash
chmod +x setup.sh
./setup.sh
```

Any existing `~/.config/nvim` is moved to a dated backup first.

> **First run:** when you start `nvim`, **Mason** installs `pyright`, `ruff` and `debugpy` into `~/.local/share/nvim/mason`. Mason needs `python3` and `python3-venv` on the system to install the Python tools.

---

## ⌨️ Shortcuts (PyCharm keymap)

This setup uses the same shortcuts as **PyCharm's "Default for GNOME" keymap** (with my customizations: `Ctrl + Y` / `Ctrl + Shift + Z` redo).
All mappings live in [`config/lua/config/keymaps.lua`](./config/lua/config/keymaps.lua).
Shortcuts written like `Space` → `g` → `d` are pressed **one after another**: tap `Space`, release it, then tap `g`, then `d`. After tapping `Space`, wait a moment for a popup that lists every key you can press next.

> **Terminal requirements:** `Ctrl + Shift + <key>`, `Ctrl + Alt + <digit>` and `Shift + Enter` only reach Neovim in terminals that support the kitty keyboard protocol, such as **Ghostty**, kitty or WezTerm (GNOME Terminal does not). The [`ghostty/`](../ghostty) config frees these keys for Neovim and moves Ghostty's own actions to `Ctrl + Alt + Shift + <same key>` (for example, new split below: `Ctrl + Alt + Shift + E`, search: `Ctrl + Alt + Shift + F`); every Ghostty action is also in its command palette, `Ctrl + Shift + P`. Install it on the machine you type on, not only on the server you SSH into.

### Navigation

| Action | Shortcut |
| :--- | :--- |
| Go to declaration, or show usages when on the declaration | `Ctrl + B` / `Ctrl + Click` |
| Go to implementation | `Ctrl + Alt + B` |
| Go to type declaration | `Ctrl + Shift + B` |
| Navigate back / forward | `Shift + Alt + Left/Right`, mouse back/forward buttons |
| Scroll horizontally | `Shift + mouse wheel` |
| Find usages | `Shift + Alt + 7` / `Ctrl + Alt + 7` |
| Call hierarchy: who calls this (incoming) | `Ctrl + Alt + H` or `Space` → `c` → `i` |
| Call hierarchy: what this calls (outgoing) | `Space` → `c` → `Shift + O` |
| Quick documentation / parameter info | `Ctrl + Q` / `Ctrl + P` |
| Next / previous error | `F2` / `Shift + F2` |
| Next / previous occurrence in results | `Shift + Alt + Down/Up` |
| Go to line | `Ctrl + G` |

### Search

| Action | Shortcut |
| :--- | :--- |
| Go to file | `Ctrl + Shift + N` (also `Space` → `Space`) |
| Go to class / symbol | `Ctrl + N` / `Ctrl + Shift + Alt + N` |
| File structure | `Ctrl + F12` |
| Find action | `Ctrl + Shift + A` |
| Recent files / recent locations | `Ctrl + E` / `Ctrl + Shift + E` |
| Find / replace in file | `Ctrl + F` / `Ctrl + R` |
| Find next / previous | `F3` / `Shift + F3` |
| Find / replace in project | `Ctrl + Shift + F` / `Ctrl + Shift + R` (also `Space` → `/`) |

File and text search include hidden and Git-ignored files (for example folders listed in `.git/info/exclude`), but always skip caches, virtualenvs and build output (`__pycache__`, `.venv`, `node_modules`, ...). Inside the search window, `Alt + H` toggles hidden files and `Alt + I` toggles ignored files.

### Editing

| Action | Shortcut |
| :--- | :--- |
| Copy selection (or current line) to the clipboard / paste | `Ctrl + Shift + C` / `Ctrl + Shift + V` |
| Undo | `Ctrl + Z` / `Alt + Backspace` |
| Redo | `Ctrl + Y` / `Ctrl + Shift + Z` / `Shift + Alt + Backspace` |
| Format current file & save all | `Ctrl + S` |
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
| Terminal | `Alt + F12` |
| Debug / Problems / Git (lazygit) | `Alt + 5` / `Alt + 6` / `Alt + 9` |
| Select Python virtualenv | `Space` → `c` → `v` |
| Markdown / HTML: start / stop the browser preview | `Space` → `c` → `p` |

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
| Side-by-side diff of the working tree | `Space` → `g` → `d` |
| History of the current file / branch | `Space` → `g` → `h` / `Space` → `g` → `Shift + H` |
| Close Diffview | `Space` → `g` → `q` |

The left side of the diff is the old version and is read-only; edit and paste on the right side.
Keys for Diffview's file list are under **Side panels** below.

### Side panels

Two side panels exist: the **file tree** (Neo-tree) and **Diffview's file list**. They open on the left; your code stays on the right.

**Opening and moving around**

| Action | Shortcut |
| :--- | :--- |
| Open / close the file tree | `Space` → `e` or `Alt + 1` |
| Show the current file in the tree | `Shift + Alt + 1` or `Alt + F1` |
| Tree of changed files only (Git) | `Space` → `g` → `e` |
| Move from the code to the panel | `Ctrl + H` |
| Move from the panel to the code | `Ctrl + L` |
| Click into either side | Mouse click |

**Inside the file tree (Neo-tree)**

| Action | Shortcut |
| :--- | :--- |
| Open file / expand folder | `Enter`, `l` or double-click |
| Collapse folder / collapse all | `h` / `z` |
| New file (end the name with `/` for a folder) | `a` |
| Rename / delete | `r` / `d` |
| Copy / cut / paste | `y` / `x` / `p` |
| Copy the file's path to the clipboard | `Shift + Y` |
| Filter files by name | `/` |
| Show / hide hidden files | `Shift + H` |
| Refresh | `Shift + R` |
| Switch view: files / open buffers / Git changes | `<` / `>` |
| Close the tree | `q` |
| List every key | `?` |

**Inside Diffview's file list**

| Action | Shortcut |
| :--- | :--- |
| Open the diff of a file | `Enter`, `o`, `l` or double-click |
| Next / previous changed file | `Tab` / `Shift + Tab` |
| Stage / unstage a file | `-` or `s` |
| Stage all / unstage all | `Shift + S` / `Shift + U` |
| Discard a file's changes (restore the left side) | `Shift + X` |
| Hide / show the file list | `Space` → `b` |
| Move into the file list | `Space` → `e` |
| Switch between list and tree view | `i` |
| Refresh | `Shift + R` |
| List every key | `g` → `?` |
| Close Diffview | `Space` → `g` → `q` |

### Not available

* **`Shift + Shift`** (Search Everywhere): terminals never send a lone `Shift` press. Use `Ctrl + Shift + N` or `Space` → `Space`.
* **Multiple carets** (`Ctrl + Shift + Up/Down`, `Alt + J`): Neovim has no built-in multi-cursor.
* **`Ctrl + W`** (extend selection): kept as Vim's window prefix. Use `Ctrl + Space` (treesitter selection).
* **`Ctrl + Shift + Q`** (switch case): Ghostty quits on this key. Use Vim's `~` / `gu` / `gU`.
* **`Ctrl + = / -`** (fold): kept for terminal zoom. Use Vim's `zo` / `zc` / `zR` / `zM`.
* **Split windows** are turned off on purpose (Diffview keeps its side-by-side layout). Use Ghostty splits instead: `Ctrl + Shift + O` (right) or `Ctrl + Alt + Shift + E` (below). If an extra window ever appears, `Ctrl + W` → `o` keeps only the current one.

---

## 🌐 Browser preview over SSH

`Space` → `c` → `p` previews the current file in a browser:

| File | Port | What you get |
| :--- | :--- | :--- |
| `.md` | `8090` | Rendered page that updates live as you type and follows your scrolling |
| `.html` | `8091` | The page with its CSS, JS and images (the file's folder is served); refresh the browser after saving |

The preview runs a small web server on the machine where Neovim runs. When you work over SSH, your laptop's browser can't reach that server by itself: it needs an **SSH tunnel** that carries the preview from the server to your laptop.

Keep the tunnel **separate from your normal SSH sessions** and start it only when you want a preview. Your work terminals stay plain SSH (open as many as you like, no warnings), and a dropped tunnel never affects them.

**One-time setup on your laptop:** add a second entry for the same server to `~/.ssh/config`, used only for the tunnel. Leave your normal entry as it is, without `LocalForward` lines.

```
Host my-server-preview
    HostName server.example.com      # same as your normal entry
    User your-user                   # same as your normal entry
    LocalForward 8090 localhost:8090
    LocalForward 8091 localhost:8091
    ServerAliveInterval 15
    ExitOnForwardFailure yes
```

**Each time you want a preview:**

1. In a laptop terminal, start the tunnel and leave it open:
   ```bash
   ssh -N my-server-preview
   ```
   `-N` means "tunnel only, no shell". On a flaky connection, use `autossh -M 0 -N my-server-preview` instead (install `autossh` first); it reconnects by itself.
2. In Neovim, open the file and press `Space` → `c` → `p`.
3. Open the URL Neovim shows (it's also copied to your clipboard) in your laptop's browser, for example `http://localhost:8090/page/1`.
4. When done, press `Space` → `c` → `p` again to stop the preview (quitting Neovim also stops it), and `Ctrl + C` in the tunnel terminal.

**Without a tunnel:** nothing breaks. Neovim works normally and `Space` → `c` → `p` still starts the preview on the server, but your laptop's browser can't reach it and shows "This site can't be reached" for `localhost:8090`. Start the tunnel and reload the page; you don't need to restart the preview. If the tunnel drops, the preview keeps running; start the tunnel again and reload.

When Neovim runs on your own machine (not over SSH), no tunnel is needed: the preview opens in your browser directly.

> The servers only listen on `127.0.0.1`, so they aren't reachable from the network. On a server shared with other users, they could open them from their own sessions while a preview is running. The HTML preview serves every file in the HTML file's folder.

---

## 🔄 Updating & uninstalling

* **Update plugins:** run `:Lazy sync` inside Neovim.
* **Update LSPs (Pyright/Ruff):** open `:Mason` and press `U` to update all tools.
* **Uninstall completely:**
  ```bash
  rm -rf ~/.local/nvim ~/.local/bin/nvim ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
  ```

---

## 🛠️ Troubleshooting

1. **Icons show up as squares:** install **JetBrainsMono Nerd Font** on the client machine (your laptop) and select it in your terminal settings.
2. **Pyright doesn't see your virtualenv's packages:** press `Space` → `c` → `v` in your project and pick the `.venv`, or start `nvim` from a terminal where the virtualenv is already activated.
3. **Mason fails to install `debugpy` on a server:** make sure `python3-venv` is installed (`sudo apt install -y python3-venv` if you have access), or use a local `uv` / `virtualenv`.
4. **A shortcut does nothing:** your terminal or desktop may be catching it. In Neovim, enter insert mode, press `Ctrl + V` and then the shortcut: if nothing appears, the key never reaches Neovim. Over SSH, the keys are handled by the terminal on your local machine, so install the [`ghostty/`](../ghostty) config there.
