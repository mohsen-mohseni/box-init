# 📝 Vim Setup (Molokai Theme & Custom Statusline)

A complete **Vim** configuration with the **Molokai** color scheme, line numbers, a custom status line and persistent undo, with no `sudo` required.

## ✨ Features
* **Color scheme:** installs and enables **Molokai** (`~/.vim/colors/molokai.vim`) with a dark background.
* **Custom status line:** shows the file name, modified flag (`%M`), file type, ASCII/hex code of the character under the cursor, line/column and scroll percentage.
* **Persistent undo:** undo history is saved in `~/.vim/backup` and survives closing and reopening a file.
* **Coding defaults:** line numbers (`set number`), current line highlight (`cursorline`), 4-space indentation (`tabstop=4`), no wrapping of long lines (`nowrap`) and `paste` mode enabled.
* **Smart search:** incremental search (`incsearch`), case-sensitive only when you type an uppercase letter (`smartcase`).

## 📂 Files in this directory
* `vimrc`: the main Vim configuration.
* `colors/molokai.vim`: the Molokai color scheme, shipped next to the script for offline, dependency-free installation.
* `setup.sh`: the install script; it backs up any existing config and places the files in `$HOME`.

## ⚙️ Installation
```bash
./setup.sh
```
