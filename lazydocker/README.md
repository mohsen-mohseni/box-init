# 🐳 lazydocker

**A full-screen Docker dashboard in the terminal, like lazygit for Git: containers, logs, stats and compose services in one screen.**

| | |
| :--- | :--- |
| **Where** | 💻🖥️ laptop & server (any machine where your user can run Docker) |
| **Needs sudo** | No |
| **Installs to** | `~/.local/bin/lazydocker` |
| **Source** | Official binary from [GitHub Releases](https://github.com/jesseduffield/lazydocker/releases) |

---

## ⚙️ Installation
Instead of typing `docker ps`, `docker logs -f`, `docker restart` and `docker exec` over and over, you see everything at once and act with single keys.

```bash
./install.sh            # answer y to [lazydocker]
# or directly:
./lazydocker/setup.sh
```

It needs a user that can use Docker (`docker ps` works without `sudo`). On a machine where you can't use Docker, it installs but has nothing to show.

## ⌨️ Usage

Run `lazydocker` (in a folder with a `docker-compose.yml`, it shows that project's services first).

| Action | Key |
| :--- | :--- |
| Move between panels (containers, images, volumes…) | `←` / `→` or `Tab` |
| Select a container | `↑` / `↓` |
| Switch the right side: logs, stats, config, top | `[` / `]` |
| Restart / stop / remove | `r` / `s` / `d` |
| Open a shell inside the container | `E` |
| Compose (in the Services panel): start one service / all / stop all | `u` / `U` / `D` |
| Hide / show stopped containers | `e` (in the Containers panel) |
| Clean up unused images, containers, volumes | `b` (bulk commands) |
| All keys / quit | `?` / `q` |

## 🔄 Updating

`./install.sh --update` (or running `./lazydocker/setup.sh` yourself) compares your `lazydocker --version` with the latest release and downloads only when they differ. Offline, the installed one is kept. `--force` downloads it again anyway.

## 🛠️ Troubleshooting

* **"permission denied … docker.sock":** your user isn't allowed to use Docker. Ask an admin to add you to the `docker` group (`sudo usermod -aG docker <user>`), then log in again.

## 🗑️ Uninstall

```bash
rm ~/.local/bin/lazydocker
```
