# 📸 shot: screenshots to the server in one command

Take a screenshot on the laptop, run `shot`, and paste the path to Claude (or anything else) on the server. No manual `scp`, and images never land in a repo.

## ⚙️ Installation (on the laptop)
```bash
./setup.sh
```
Installs `shot` into `~/.local/bin` (no `sudo`). The first run asks for the server's SSH host, the name you use in `ssh <host>` (from `~/.ssh/config`), and remembers it.

## ⌨️ Usage

1. Take a screenshot: `Print Screen` (GNOME saves it in `~/Pictures/Screenshots`).
2. In a laptop terminal, run `shot`.
3. The server path is copied to your clipboard. Paste it to Claude with `Ctrl + Shift + V`.

| Command | What it does |
| :--- | :--- |
| `shot` | Send the newest screenshot |
| `shot 3` | Send the 3 newest (all paths are copied) |
| `shot file.png other.jpg` | Send these images |
| `shot --host` | Change the server |
| `SHOT_HOST=other-server shot` | Send to another server just this once |

On the server, files go to `~/screenshots` with names like `shot-20261231-101530.png` (the time the screenshot was taken, no spaces). Files older than 7 days are deleted from there on each run.

## 🛠️ Troubleshooting

* **The path isn't in the clipboard:** run `shot` in Ghostty (it accepts clipboard writes from programs) or install `wl-clipboard`. The path is always printed too, so you can copy it by hand.
* **It asks for a password every time:** set up an SSH key for the server, or reuse connections with `ControlMaster auto` in `~/.ssh/config`.
* **"No screenshots found":** your screenshots are saved somewhere else. Pass the files directly: `shot ~/Desktop/*.png`.
