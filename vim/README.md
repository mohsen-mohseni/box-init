# 📝 vim

**A complete Vim setup for servers: the Molokai theme, a detailed status line, persistent undo and sensible coding defaults. Works fully offline.**

| | |
| :--- | :--- |
| **Where** | 💻🖥️ laptop & server (handy on servers where you don't want the full Neovim IDE) |
| **Needs sudo** | No (Vim itself must be installed: `sudo apt install -y vim`) |
| **Installs to** | `~/.vimrc`, `~/.vim/colors/molokai.vim`, `~/.vim/backup/` |

---

## ✨ Features

| Feature | Details |
| :--- | :--- |
| **Color scheme** | **Molokai** with a dark background, shipped in this repo, so no download is needed |
| **Status line** | File name, modified flag (`%M`), file type, ASCII/hex code of the character under the cursor, line/column and scroll percentage |
| **Persistent undo** | Undo history is saved in `~/.vim/backup`, so you can undo changes even after closing and reopening a file |
| **Coding defaults** | Line numbers, current-line highlight, 4-space indentation, no wrapping of long lines, 10 lines of context when scrolling, syntax highlighting and file-type indentation |
| **Search** | Incremental and highlighted; case-insensitive unless you type an uppercase letter (`smartcase`) |
| **Command line** | 1,000 commands of history, and a `Tab` completion menu that works like Bash's (images, PDFs and `.pyc` files are skipped) |
| **Paste mode** | On by default, so pasting code from the clipboard keeps its indentation |

## 📂 Files

| File | Purpose |
| :--- | :--- |
| `vimrc` | The configuration, with a comment on every setting |
| `colors/molokai.vim` | The color scheme |
| `setup.sh` | Installs the files (backing up `~/.vimrc` first if you edited it) |

## ⚙️ Installation

```bash
./install.sh            # answer y to [vim]
# or directly:
./vim/setup.sh
```

If you edited `~/.vimrc` since box-init placed it, it's backed up first as `~/.vimrc.bak.<date>`; otherwise it's simply replaced.

## 🔄 Updating

`./install.sh --update` copies `vimrc` and the theme again every time (backing up `~/.vimrc` only if you edited it). Nothing is downloaded.

## 🗑️ Uninstall

```bash
rm ~/.vimrc ~/.vim/colors/molokai.vim
```
Restore your old config from `~/.vimrc.bak.<date>` if you had one.
