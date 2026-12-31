# 📸 shot

**Screenshots from your laptop to the server in one command: take a screenshot, run `shot`, paste the path to Claude.**

| | |
| :--- | :--- |
| **Where** | 💻 laptop only (the machine that takes the screenshots) |
| **Needs sudo** | No |
| **Installs to** | `~/.local/bin/shot`; remembers the server in `~/.config/shot/host` |
| **Requires** | `ssh` / `scp` access to the server (uses your `~/.ssh/config`) |

---

## ⚙️ Installation
No manual `scp`, and screenshots never end up in a repo.

```bash
./install.sh --laptop   # answer y to [shot]
# or directly:
./shot/setup.sh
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

## 🧭 How it works

1. Finds your screenshots folder (`~/Pictures/Screenshots`, or your localized Pictures folder).
2. Picks the newest image(s) and renames the copies to `shot-YYYYmmdd-HHMMSS.<ext>`, using the time the screenshot was taken.
3. Creates `~/screenshots` on the server, deletes files there older than 7 days, and copies the images with `scp`.
4. Copies the server paths to your clipboard (via `wl-copy`, `xclip`, or the terminal's OSC 52), and prints them.

## 🔄 Updating

`./install.sh --update` copies the `shot` script again every time. Nothing is downloaded.

## 🛠️ Troubleshooting

* **The path isn't in the clipboard:** run `shot` in Ghostty (it accepts clipboard writes from programs) or install `wl-clipboard`. The path is always printed too, so you can copy it by hand.
* **It asks for a password every time:** set up an SSH key for the server, or reuse connections with `ControlMaster auto` in `~/.ssh/config`.
* **"No screenshots found":** your screenshots are saved somewhere else. Pass the files directly: `shot ~/Desktop/*.png`.

## 🗑️ Uninstall

```bash
rm ~/.local/bin/shot
rm -rf ~/.config/shot
```
On the server, `~/screenshots` can be deleted any time.
