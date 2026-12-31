# 🛠️ box-init

**One command to set up an Ubuntu laptop or server for development. No `sudo`, every part optional, easy to keep up to date.**

![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04%2B-E95420?logo=ubuntu&logoColor=white)
![Shell](https://img.shields.io/badge/shell-Bash%204%2B-4EAA25?logo=gnubash&logoColor=white)
![Rootless](https://img.shields.io/badge/sudo-not%20required-2ea44f)
![GNOME](https://img.shields.io/badge/GNOME-45%2B-4A86CF?logo=gnome&logoColor=white)

box-init installs a PyCharm-style Neovim IDE, the Ghostty terminal, a better Bash, and a set of GNOME improvements. Everything goes into your home directory, comes from official sources, and asks before it installs.

## ✨ Why box-init

* **Rootless:** works on shared servers where you have no `sudo`.
* **Modular:** nine modules, each optional; the GNOME extensions are even asked one by one.
* **Laptop or server:** every module is labeled, and `--laptop` / `--server` show only what fits.
* **Safe updates:** configs are applied every time, and nothing is downloaded unless a newer version is out. Offline, what you have keeps working.

## 🚀 Quick start

```bash
git clone https://github.com/mohsen-mohseni/box-init.git ~/box-init && cd ~/box-init

./install.sh --laptop        # on your laptop: asks y/N for each module
./install.sh --server        # on a server or VM
./install.sh --laptop -y     # everything, no questions
./install.sh --update        # later: pull and update this machine
```

## 📦 Modules

| Module | Where | What you get |
| :--- | :--- | :--- |
| [**neovim**](./neovim) | 💻🖥️ | PyCharm replacement for Python/Django: PyCharm shortcuts, Pyright, Ruff, debugger, Git diff review |
| [**ghostty**](./ghostty) | 💻 | Ghostty terminal with Monokai Pro, 100k scrollback, keys freed for Neovim |
| [**bash**](./bash) | 💻🖥️ | Readable prompt, aliases, and large history shared between terminals |
| [**ble-sh**](./ble-sh) | 💻🖥️ | Autosuggestions and syntax highlighting while you type |
| [**vim**](./vim) | 💻🖥️ | Vim with Molokai, a detailed status line and persistent undo |
| [**desktop-gnome**](./desktop-gnome) | 💻 | GNOME extensions: Alt-Tab per monitor, [Vitals](./desktop-gnome/VITALS.md), Search Light, GSConnect, Blur my Shell, rounded corners |
| [**clipboard**](./clipboard) | 💻 | Clipboard history for every app, even over SSH (`Super + Shift + V`) |
| [**shot**](./shot) | 💻 | Send your latest screenshot to the server with one command |
| [**lazydocker**](./lazydocker) | 💻🖥️ | Full-screen Docker dashboard in the terminal |

💻 laptop · 🖥️ server

## 📚 Documentation

* **[User guide](./docs/guide.md):** installing, updating, every command, what each module changes, troubleshooting.
* **Each module's README:** features, usage, updating and uninstalling.
* **Neovim:** [shortcuts](./neovim/docs/shortcuts.md) · [browser preview](./neovim/docs/browser-preview.md) · [troubleshooting](./neovim/docs/troubleshooting.md)

## 📋 Requirements

Ubuntu 22.04+ with `bash`, `curl`, `git`, `tar` and `xz-utils`. Neovim also needs `python3-venv`; the laptop modules need a GNOME desktop. No module needs `sudo`.

## 🤝 Contributing

Issues and pull requests are welcome; read the [contributing guide](./CONTRIBUTING.md) first. Please follow the [Code of Conduct](./CODE_OF_CONDUCT.md), and report security problems privately as described in [SECURITY.md](./SECURITY.md).

## 📄 License

[MIT](./LICENSE) © Mohsen Mohseni
