# 📋 clipboard

**A history of everything you copy, in every app: like PyCharm's "Paste from History", for the whole laptop.**

| | |
| :--- | :--- |
| **Where** | 💻 laptop only (it needs a GNOME desktop session; on a server or over SSH, setup does nothing) |
| **Needs sudo** | No |
| **Installs to** | `~/.local/share/gnome-shell/extensions/clipboard-indicator@tudmotu.com/` |
| **Source** | The [Clipboard Indicator](https://extensions.gnome.org/extension/779/clipboard-indicator/) extension from the official GNOME Extensions website |

---

## ⚙️ Installation
```bash
./install.sh --laptop   # answer y to [clipboard]
# or directly:
./clipboard/setup.sh
```
Then **log out and log back in once**: on Wayland, GNOME only picks up new extensions at login. A clipboard icon appears in the top bar.

## ⌨️ Usage

| Action | How |
| :--- | :--- |
| Open the history | `Super + Shift + V`, or click the clipboard icon in the top bar |
| Find an older copy | Type in the search box at the top of the list |
| Use an item | Click it (or select it with the arrows and press `Enter`): it goes back into the clipboard. Then paste as usual: `Ctrl + V`, or `Ctrl + Shift + V` in Ghostty and Neovim |
| Keep an item forever | The ☆ (pin) button next to it |
| Delete an item | The ✕ button next to it |
| Pause recording (passwords, tokens) | **Private mode** switch in the menu |
| Clear the history | The trash button in the menu |

## 🌍 What gets recorded

Everything that lands in the laptop's clipboard, from any app:

| Where you copy | Recorded? |
| :--- | :--- |
| Chrome, Slack, any app (`Ctrl + C`) | Yes |
| Ghostty, also over SSH (`Ctrl + Shift + C`) | Yes |
| Neovim on the server (`y` or `Ctrl + Shift + C`) | Yes: the Neovim config sends copies over SSH to the laptop (OSC 52) |
| Text only selected with the mouse, not copied | No (Linux keeps it in a separate "selection" clipboard) |
| Commands on the server that copy (for example `xclip`) | No: that copy stays on the server |

## 🔧 Settings applied by `setup.sh`

* History of the last **100** copies; a picked item moves to the top.
* `Super + Shift + V` opens the history.
* The extension's other shortcuts (`Ctrl + F8` … `Ctrl + F12`) are **off**: they would take keys from every app (Neovim uses `Ctrl + F8` for breakpoints and `Ctrl + F12` for file structure), and `Ctrl + F10` would wipe the history.

Change anything else in its settings:
```bash
gnome-extensions prefs clipboard-indicator@tudmotu.com
```

## 🔄 Updating

`./install.sh --update` applies box-init's settings above again every time, and downloads Clipboard Indicator only when extensions.gnome.org has a newer version than yours. Offline, the installed version is kept and the settings are still applied. Settings you change yourself (other than those) are kept.

## 🛠️ Troubleshooting

* **No icon after logging back in:** check `gnome-extensions info clipboard-indicator@tudmotu.com`. `State:` should say `ACTIVE`; if it says `DISABLED`, run `gnome-extensions enable clipboard-indicator@tudmotu.com`. If extensions are off globally, turn them on with `gsettings set org.gnome.shell disable-user-extensions false`.
* **"Could not find a Clipboard Indicator release":** your GNOME version has no build. Download the zip for your version from https://extensions.gnome.org/extension/779/clipboard-indicator/ and run `gnome-extensions install --force <file>.zip`.

## 🗑️ Uninstall

```bash
gnome-extensions uninstall clipboard-indicator@tudmotu.com
```
