# 🐳 lazydocker

A full-screen Docker dashboard in the terminal, like lazygit for Git: containers, logs, stats and compose services in one screen instead of typing `docker ps`, `docker logs -f`, `docker restart` and `docker exec` over and over.

Installs the official binary from **GitHub Releases** into `~/.local/bin`, with no `sudo`. Running `./setup.sh` again updates it to the latest release.

## ⚙️ Installation
```bash
./setup.sh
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

## 🛠️ Troubleshooting

* **"permission denied … docker.sock":** your user isn't allowed to use Docker. Ask an admin to add you to the `docker` group (`sudo usermod -aG docker <user>`), then log in again.
* **Uninstall:** `rm ~/.local/bin/lazydocker`
