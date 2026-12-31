# Contributing to box-init

Thanks for your interest! Bug reports, ideas and pull requests are all welcome. This guide explains how the project is organized and what a change needs before it's merged.

By taking part, you agree to follow the [Code of Conduct](./CODE_OF_CONDUCT.md).

## 💬 Ways to help

* **Report a bug:** open an issue with the **Bug report** template; include the command you ran and its full output.
* **Suggest a feature or a new module:** open an issue with the **Feature request** template first, so we can agree on the approach before you write code.
* **Fix something:** small fixes (typos, docs, an obvious bug) can go straight to a pull request.
* **Security problems:** don't open an issue; follow [SECURITY.md](./SECURITY.md).

## 🧩 How the project is organized

Each module is a folder with a `setup.sh` and a `README.md`. `install.sh` asks which modules to set up, runs their `setup.sh`, and handles `--update`, `--laptop` / `--server` and `-y`. See the [user guide](./docs/guide.md) for the full picture.

## ✅ Rules every `setup.sh` follows

| Rule | What it means |
| :--- | :--- |
| **Rootless** | Never call `sudo`. Install into `~/.local`, `~/.config` or the user's dotfiles. If something needs root, print the command for the user instead |
| **Safe to re-run** | Running it twice in a row must work and change nothing the second time except re-applying the config |
| **Configs always applied** | Every run deploys the module's config again |
| **Downloads version-checked** | Compare the installed version with the latest and download only when they differ; honor `BOX_INIT_FORCE=1` (from `--force`) to download anyway |
| **Works offline** | If the version check fails and something is already installed, keep it, warn, and still apply the config. Only fail when nothing is installed and nothing can be downloaded |
| **Official sources** | GitHub Releases, extensions.gnome.org, or files shipped in this repo. No third-party mirrors, no `curl \| sh` |
| **Non-destructive** | Back up a config the user edited (`*.bak.YYYYmmdd-HHMMSS`) before replacing it; don't back up untouched ones |
| **Clear output** | `==>` for steps, `✅` done, `⚠️` warning, `❌` error, `ℹ️` info. Say what happened in plain words; send long tool output to a log file |
| **Strict Bash** | Start with `#!/usr/bin/env bash` and `set -euo pipefail` |

## ➕ Adding a module

1. Create `<module>/setup.sh` (executable) and `<module>/README.md`.
2. Register it in `install.sh`:
   * add a line to `CATALOG`: `"name|where|one-line description"`, where *where* is `laptop`, `server` or `both`;
   * add a detection rule to `is_installed()` (a file or folder its setup creates), so `--update` finds it.
3. Add it to the modules table in `README.md`, and to the tables in `docs/guide.md` (where things are installed, and how downloads are checked if it downloads anything).
4. Write its README with the same sections as the others: a header table (**Where**, **Needs sudo**, **Installs to**, **Source**), Features, Installation, Updating, Troubleshooting, Uninstall.

## 🧪 Testing your change

There's no CI yet, so please check these by hand:

```bash
bash -n install.sh */setup.sh                # syntax
shellcheck install.sh */setup.sh             # if you have it

# Run your module twice in a throwaway home: the second run must download nothing
T=$(mktemp -d); touch "$T/.bashrc"
HOME=$T bash <module>/setup.sh
HOME=$T bash <module>/setup.sh

# Offline behavior: point HTTPS at a dead proxy
HOME=$T https_proxy=http://127.0.0.1:9 bash <module>/setup.sh
```

For GNOME modules, test on a real GNOME session (log out and back in after installing). In your pull request, mention what you tested and where (Ubuntu version, GNOME version, laptop or server).

## 📝 Commits and pull requests

* One topic per pull request; keep it focused.
* Commit messages: `<module>: what changed`, in the imperative, for example `neovim: skip the download when Neovim is up to date`. Use `docs:` for documentation-only changes.
* Update the module's README (and `docs/guide.md` if behavior changed) in the same pull request.
* Fill in the pull request template.
