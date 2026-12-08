# 🐚 Bash Customizations

Customizes **Bash** with a colored prompt, handy aliases and safe loading of development tools, with no `sudo` required.

## ✨ Features
* **Readable prompt:** `user@host` in cyan and the current directory in bold blue, so commands stand out in busy output.
* **User binaries on `PATH`:** `~/.local/bin` is automatically prepended to `PATH`.
* **Handy aliases:**
  * `gpush`: push the current Git branch straight to `origin`.
  * `ls`, `grep`, `diff`: colored output enabled automatically.
  * `cursor` and `pipe`: enabled automatically when the binaries exist on the system.
* **Safe tool loading:** `kubectl completion`, `nvm` and `ble.sh` are loaded only when installed, so a bare VM shows no errors.

## ⚙️ Installation
```bash
./setup.sh
source ~/.bashrc
```
