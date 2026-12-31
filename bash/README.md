# 🐚 bash

**A cleaner, faster Bash: a readable prompt, colored tools, handy aliases, and a command history you never lose.**

| | |
| :--- | :--- |
| **Where** | 💻🖥️ laptop & server |
| **Needs sudo** | No |
| **Installs to** | `~/.bashrc.devkit`, plus one `source` line in `~/.bashrc` |

---

## ✨ Features

### Readable prompt
`user@host` in bold cyan and the current directory in bold blue (`user@host:~/project$`), so your commands stand out in long, busy output.

### Colors and aliases
| Alias / setting | What it does |
| :--- | :--- |
| `ls`, `grep`, `diff` | Colored output, always |
| `gpush` | Push the current Git branch to `origin` (`git push origin <current-branch>`) |
| `pipe` | Terminal pipes animation; only defined when `pipes-sh` is installed (`/usr/games/pipes`) |
| `cursor` | Starts the Cursor editor AppImage with `--no-sandbox`; only defined when `cursor.AppImage` exists in `/usr/local/bin` or `~/.local/bin` |
| Git colors | Sets `git config --global color.ui auto` once, so Git output is colored |
| `PATH` | `~/.local/bin` comes first, so every tool box-init installs there is found |

### History that isn't lost
* **Saved instantly, shared everywhere.** Every command is saved the moment it runs, and every open terminal sees the other terminals' commands at its next prompt (`↑` / `Ctrl + R`), on the laptop and on servers alike.
* **Big.** Up to 100,000 commands in memory and 200,000 in the file; Ubuntu's default keeps only 2,000.
* **Clean.** Duplicates aren't saved, and neither are commands you start with a space (handy for one-off commands containing secrets).
* **Its own file:** `~/.local/state/bash/history`. Ubuntu's `~/.bashrc` cuts `~/.bash_history` to 2,000 lines before box-init loads, so the history lives in a separate file. Your existing `~/.bash_history` is copied into it the first time.
* With [ble.sh](../ble-sh) installed, ble.sh shares the history itself (`bleopt history_share`); without it, Bash's `history -a; history -n` does the same.

### Safe tool loading
These are loaded only when they're installed, so a bare VM never shows errors at login:

| Tool | What's loaded |
| :--- | :--- |
| `kubectl` | Tab completion for `kubectl` |
| `nvm` | Node Version Manager and its completion (`~/.nvm`) |
| ble.sh | Autosuggestions and syntax highlighting ([ble-sh module](../ble-sh)) |
| JetBrains | `~/.jetbrains.vmoptions.sh`, if present |

---

## ⚙️ Installation

```bash
./install.sh            # answer y to [bash]
# or directly:
./bash/setup.sh
source ~/.bashrc        # or open a new terminal
```

Setup copies `bashrc.custom` to `~/.bashrc.devkit` and appends one line to `~/.bashrc` (only once):

```bash
[ -f "$HOME/.bashrc.devkit" ] && source "$HOME/.bashrc.devkit"
```

Your own `~/.bashrc` stays as it is. Put personal changes there, not in `~/.bashrc.devkit`, which is replaced on every update.

## 🔄 Updating

`./install.sh --update` copies `bashrc.custom` to `~/.bashrc.devkit` again every time. Nothing is downloaded. Open a new terminal afterwards.

## 🗑️ Uninstall

```bash
rm ~/.bashrc.devkit
sed -i '/bashrc.devkit/d; /# Load box-init custom settings/d' ~/.bashrc
```
Your history in `~/.local/state/bash/history` is kept; delete it too if you want.
