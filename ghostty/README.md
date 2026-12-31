# 🖥️ ghostty

**The Ghostty terminal, set up for backend and SRE work: Monokai Pro, JetBrains Mono, 100,000 lines of scrollback, and the keys the Neovim module needs.**

| | |
| :--- | :--- |
| **Where** | 💻 laptop only (install it on the machine you type on; over SSH, keys are handled by your local terminal) |
| **Needs sudo** | No |
| **Installs to** | `~/.config/ghostty/config` (and `~/.local/bin/ghostty` when it installs the app) |

---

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
  | `Alt + 1 / 5 / 6 / 9` | Tool windows | switch tabs with `Ctrl + Tab` / `Ctrl + Shift + Tab` |

  Every Ghostty action is also available from the command palette, `Ctrl + Shift + P`.

## ⌨️ Useful shortcuts

Ghostty's built-in Linux shortcuts, with this config's changes. Use **splits and tabs here instead of Neovim windows** (Neovim splits are turned off).

**Splits**

| Action | Shortcut |
| :--- | :--- |
| New split to the right | `Ctrl + Shift + O` |
| New split below | `Ctrl + Alt + Shift + E` |
| Move to the split left / right / above / below | `Ctrl + Shift + Arrow` |
| Zoom the current split (full size) / back | `Ctrl + Shift + Enter` |
| Close the current split (the last one closes the tab) | `Ctrl + Shift + W`, or `exit` / `Ctrl + D` in the shell |

Resize a split by dragging its border with the mouse. Moving between splits uses `Ctrl + Shift + Arrow` instead of Ghostty's default `Ctrl + Alt + Arrow`, which GNOME uses to switch workspaces.

**Tabs & windows**

| Action | Shortcut |
| :--- | :--- |
| New tab | `Ctrl + Shift + T` |
| Next / previous tab | `Ctrl + Tab` / `Ctrl + Shift + Tab` |
| Go to tab 2, 3, 4, 7, 8 | `Alt + <number>` (`Alt + 1/5/6/9` belong to Neovim) |
| New window | command palette (`Ctrl + Shift + N` belongs to Neovim) |
| Full screen | `F11` |

**Text, scrolling & search**

| Action | Shortcut |
| :--- | :--- |
| Copy / paste | `Ctrl + Shift + C` / `Ctrl + Shift + V` |
| Search the output | `Ctrl + Alt + Shift + F` |
| Select all | `Ctrl + Alt + Shift + A` |
| Scroll a page up / down | `Shift + Page Up` / `Shift + Page Down` |
| Scroll to top / bottom | `Shift + Home` / `Shift + End` |
| Save the scrollback to a file (path is pasted) | `Ctrl + Alt + Shift + J` |

**Other**

| Action | Shortcut |
| :--- | :--- |
| Command palette (every action, searchable) | `Ctrl + Shift + P` |
| Font bigger / smaller / reset | `Ctrl + =` / `Ctrl + -` / `Ctrl + 0` |
| Reload the config | `Ctrl + Shift + ,` |
| Open the config file | `Ctrl + ,` |
| Quit Ghostty (close the window) | `Alt + F4` (`Ctrl + Shift + Q` is turned off: it closed every window at once) |

To see the exact shortcuts of your installed version, run `ghostty +list-keybinds`.

## ⚙️ Installation

```bash
./install.sh --laptop   # answer y to [ghostty]
# or directly:
./ghostty/setup.sh
```

* **Config:** always placed at `~/.config/ghostty/config`; an existing config is backed up first (`config.bak.<date>`).
* **The app:** if Ghostty is already installed, it's kept as it is. If not, setup looks for an official AppImage; when there's none for your system, it suggests the rootless Flatpak instead:
  ```bash
  flatpak install --user flathub com.mitchellh.ghostty
  ```
* **Headless servers:** only the config is placed, the app is skipped.

Restart Ghostty completely after installing (close every window, or `pkill ghostty`). If it reports a config error, run `ghostty +validate-config`.

## 🔄 Updating

`./install.sh --update` places `config.ghostty` again every time (the current config is backed up first). Reload the config in a running Ghostty with `Ctrl + Shift + ,`. The Ghostty app itself is updated by however you installed it (Flatpak, package manager).

## 🗑️ Uninstall

```bash
rm ~/.config/ghostty/config        # restore a backup from config.bak.<date> if you had one
rm -f ~/.local/bin/ghostty         # only if box-init installed the app
```
