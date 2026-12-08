# 🖥️ Ghostty Terminal Setup

Installs and configures the fast **Ghostty** terminal for backend development and SRE work.

## ✨ Features
* **Theme and font:** **Monokai Pro** theme with **JetBrains Mono** (size 12) and a steady, non-blinking block cursor.
* **Long logs:** `100,000` lines of scrollback for reviewing `kubectl`, `docker` and `journalctl` output.
* **Sensible window:** opens at `170x50` in `HOME`, and closes tabs without an extra confirmation prompt.
* **PyCharm-style Neovim shortcuts:** frees the keys the [`neovim/`](../neovim) module uses and moves Ghostty's own actions on them to `Ctrl + Alt + Shift + <same key>`:

  | Key | Neovim | Ghostty action moved to |
  | :--- | :--- | :--- |
  | `Ctrl + Shift + E` | Recent Locations | `Ctrl + Alt + Shift + E` (new split below) |
  | `Ctrl + Shift + F` | Find in Files | `Ctrl + Alt + Shift + F` (search) |
  | `Ctrl + Shift + A` | Find Action | `Ctrl + Alt + Shift + A` (select all) |
  | `Ctrl + Shift + J` | Join Lines | `Ctrl + Alt + Shift + J` (save scrollback to file) |
  | `Ctrl + Shift + N` | Go to File | new window: use the command palette |
  | `Alt + 1 / 5 / 6 / 9` | Tool windows | switch tabs with `Ctrl + Tab` or `Ctrl + Shift + Left/Right` |

  Every Ghostty action is also available from the command palette, `Ctrl + Shift + P`.

## ⚙️ Installation
* The config is always placed at `~/.config/ghostty/config` (any existing config is backed up first).
* On systems with a graphical desktop, the latest official release is installed without `sudo` into `~/.local/bin/ghostty`. On headless servers/VMs, the GUI binary is skipped automatically.
* Install it on the machine you type on. When you SSH into a server, the keys are handled by your local terminal.

```bash
./setup.sh
```

Restart Ghostty after installing. If it reports a config error, run `ghostty +validate-config`.
