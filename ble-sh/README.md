# 👻 ble-sh

**Fish-style autosuggestions and syntax highlighting for Bash.** As you type, the rest of a matching command from your history appears in faint gray after the cursor; press `→` to accept it.

| | |
| :--- | :--- |
| **Where** | 💻🖥️ laptop & server |
| **Needs sudo** | No (no compiling either) |
| **Installs to** | `~/.local/share/blesh/`, one line in `~/.blerc` |
| **Source** | Official precompiled release of [ble.sh](https://github.com/akinomyoga/ble.sh) from GitHub Releases |

---

## ✨ Features

| Feature | How it works |
| :--- | :--- |
| **Autosuggestions** | Typing the start of a previous command shows the rest in gray (`fg=242`). `→` (or `End`) accepts all of it |
| **Syntax highlighting** | Commands, options, strings and paths are colored while you type; an unknown command turns red before you press `Enter` |
| **Better completion** | `Tab` shows a menu you can move through with the arrow keys |
| **Shared history** | With the [bash](../bash) module, ble.sh shares history between all open terminals |

## ⚙️ Installation

```bash
./install.sh            # answer y to [ble-sh]
# or directly:
./ble-sh/setup.sh
```

Then set up the [bash](../bash) module too (if you haven't): it's what loads ble.sh in every interactive shell. Open a new terminal.

## 🔄 Updating

`./install.sh --update` applies the `~/.blerc` setting again every time, and downloads ble.sh only when the latest release differs from the installed one (remembered in `~/.local/share/blesh/.box-init-release`). Offline, the installed one is kept. `--force` downloads it again anyway.

## 🛠️ Troubleshooting

* **No gray suggestions:** check that `~/.local/share/blesh/ble.sh` exists and that the bash module is set up (`grep bashrc.devkit ~/.bashrc`). Then open a new terminal.
* **Suggestions are hard to see:** change the color in `~/.blerc`, for example `ble-face auto_complete=fg=245`.

## 🗑️ Uninstall

```bash
rm -rf ~/.local/share/blesh
sed -i '/ble-face auto_complete=/d' ~/.blerc
```
