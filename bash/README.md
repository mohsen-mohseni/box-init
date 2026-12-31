# 🐚 Bash Customizations

Customizes **Bash** with a colored prompt, handy aliases and safe loading of development tools, with no `sudo` required.

## ✨ Features
* **Readable prompt:** `user@host` in cyan and the current directory in bold blue, so commands stand out in busy output.
* **User binaries on `PATH`:** `~/.local/bin` is automatically prepended to `PATH`.
* **Handy aliases:**
  * `gpush`: push the current Git branch straight to `origin`.
  * `ls`, `grep`, `diff`: colored output enabled automatically.
  * `cursor` and `pipe`: enabled automatically when the binaries exist on the system.
* **History that isn't lost:**
  * Every command is saved the moment it runs, and every open terminal sees the others' commands at its next prompt (`↑` / `Ctrl + R`).
  * Up to 100,000 commands in memory and 200,000 in the file (Ubuntu's default keeps 2,000); duplicates and commands starting with a space aren't saved.
  * Stored in `~/.local/state/bash/history`: Ubuntu's `~/.bashrc` cuts `~/.bash_history` to 2,000 lines before box-init loads, so the history lives in its own file. Your existing `~/.bash_history` is copied into it the first time.
* **Safe tool loading:** `kubectl completion`, `nvm` and `ble.sh` are loaded only when installed, so a bare VM shows no errors.

## ⚙️ Installation
```bash
./setup.sh
source ~/.bashrc
```
