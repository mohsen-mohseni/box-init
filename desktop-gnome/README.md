# 🖥️ GNOME desktop extensions

**💻 Laptop only** (it needs a GNOME desktop session). Makes GNOME more modern and productive without replacing it: a set of GNOME extensions, installed for your user only (`~/.local/share/gnome-shell/extensions`) from the official GNOME Extensions API, with no `sudo`. Each one is optional, and the settings are chosen to stay light on the CPU and GPU.

## ⚙️ Installation
```bash
./setup.sh                      # asks about each extension (y/N)
./setup.sh --laptop             # the same, asking only about extensions for a laptop
./setup.sh --all                # installs all of them without asking
./setup.sh --only vitals,blur   # installs just these, without asking
./setup.sh --list               # shows every extension: key, where it belongs, description
```
`./install.sh` (and `./install.sh --laptop`) asks about each extension directly, then installs only the ones you picked. Every extension is labeled with where it belongs; all of them are **💻 laptop only**, because GNOME extensions need a desktop session, so `./install.sh --server` doesn't ask about them.
Then **log out and log back in once**: on Wayland, GNOME only picks up new extensions at login.

* Extensions already installed are **checked for a new version** without asking, and only downloaded again when one is out; you're only asked about the ones you don't have yet. Run `./setup.sh` again any time to add one you skipped.
* `./install.sh --update` updates only the extensions installed on that laptop and never asks.
* box-init's settings (listed below) are applied again on every update. Other settings you change yourself are kept.

## ✨ Extensions

| Extension | What it does | Cost on performance |
| :--- | :--- | :--- |
| **Advanced Alt-Tab** | `Alt + Tab` cycles only through the windows on the current monitor | None |
| **Vitals** | CPU, memory, temperature and download speed in the middle of the top bar | Tiny: reads a few system files every 5 s |
| **Search Light** | Spotlight-style search box (`Super + F`) | None until you open it |
| **GSConnect** | Connects your Android phone | Small background service |
| **Blur my Shell** | Frosted-glass blur behind the top bar, dock and overview | Low with box-init's settings (see below) |
| **Rounded Window Corners** | Rounded corners on every window | Low: maximized, fullscreen and GNOME's own apps are skipped |

### 🔀 Advanced Alt-Tab
With two monitors, `Alt + Tab` shows only the windows on the monitor you're working on.

### 📊 Vitals
Shows CPU use, memory use, the hottest temperature sensor and download speed in the middle of the top bar, next to the clock. Click it for every other reading (each sensor, fans, disks, upload speed, Wi-Fi quality, …); click a reading in the menu to pin it to the top bar.

* box-init settings: those four readings in the top bar, centered, and **no public-IP lookup** (by default Vitals asks an outside website every minute).
* **What every reading means, in plain terms: [VITALS.md](./VITALS.md).**
* More options: `gnome-extensions prefs Vitals@CoreCoding.com`

### 🔍 Search Light
Press **`Super + F`** for a floating search box in the middle of the screen: type to find apps, files and settings, `Enter` to open, `Esc` to close. Faster than the full-screen overview, with no animation.

* box-init settings: the `Super + F` shortcut (it has none by default). `Super + Space` would be the obvious choice, but GNOME uses it to switch the keyboard layout (for example English/Persian), and `Ctrl + Space` is completion in Neovim. If `Super + F` is already used on your laptop, `setup.sh` warns you.
* Its own background blur is off (Blur my Shell already covers the rest of the desktop).
* More options: `gnome-extensions prefs search-light@icedman.github.com`

### 📱 GSConnect
Connects your Android phone to the laptop over your Wi-Fi, without any cloud service:
* phone notifications on the laptop (and reply to messages from them)
* a **shared clipboard**: copy on the phone, paste on the laptop, and the other way round
* send files both ways, and browse the phone's files
* use the phone as a remote control or touchpad, find a lost phone (it rings)

**One-time pairing:**
1. Install **KDE Connect** on the phone (Google Play or F-Droid).
2. Connect the phone and the laptop to the same Wi-Fi.
3. On the laptop: top-right menu → **GSConnect** (or `gnome-extensions prefs gsconnect@andyholmes.github.io`), pick the phone and press **Pair**; accept on the phone.
4. On the phone, give KDE Connect the permissions for the features you want (notifications, files, …).

If the phone doesn't appear and the firewall is on (`sudo ufw status` shows *active*), ports 1714–1764 (TCP and UDP) must be open. Some company or guest Wi-Fi networks block phones from seeing laptops; use your phone's hotspot or home Wi-Fi then.

### 🧊 Blur my Shell
Frosted-glass blur behind the top bar, the dock, the overview and menus.

* box-init settings, chosen for performance: the top bar, the dock and menus use **static blur** (the wallpaper is blurred once and reused, instead of every frame), and **app windows are never blurred**, which is the costly part. The overview blur only runs while the overview is open.
* More options: `gnome-extensions prefs blur-my-shell@aunetx`

### ⬜ Rounded Window Corners
Rounded corners on every window, including apps that draw square ones, so everything looks consistent.

* Its defaults are already light, so box-init keeps them: maximized and fullscreen windows aren't processed, and GNOME's own apps, which are already rounded, are skipped.
* More options: `gnome-extensions prefs rounded-window-corners@fxgn`

## 🛠️ Troubleshooting

* **An extension doesn't show up after installing:** log out and back in. Then check `gnome-extensions info <uuid> | grep State`; it should say `ACTIVE`. If it says `INACTIVE`, run `gnome-extensions enable <uuid>`.
* **Something feels slow or glitchy:** turn extensions off one by one in the **Extensions** app (or `gnome-extensions disable <uuid>`) to find which one. Blur my Shell and Rounded Window Corners are the ones that touch graphics.
* **Remove one:** `gnome-extensions uninstall <uuid>`. The UUIDs are: `advanced-alt-tab@G-dH.github.com`, `Vitals@CoreCoding.com`, `search-light@icedman.github.com`, `gsconnect@andyholmes.github.io`, `blur-my-shell@aunetx`, `rounded-window-corners@fxgn`.

## 🎞️ Optional terminal animations
If the `pipes-sh` and `cava` packages are installed (see the prerequisites in the root README), the `/usr/games/pipes` (or `pipe`) and `cava` commands are available.
