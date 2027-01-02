# 🖥️ desktop-gnome

**A more modern, more productive GNOME, without replacing it.** Six optional extensions, each one asked separately, with settings chosen to stay light on the CPU and GPU.

| | |
| :--- | :--- |
| **Where** | 💻 laptop only (GNOME extensions need a desktop session) |
| **Needs sudo** | No |
| **Installs to** | `~/.local/share/gnome-shell/extensions/<uuid>/`, plus GNOME settings via `gsettings` |
| **Source** | The official GNOME Extensions website ([extensions.gnome.org](https://extensions.gnome.org)) |

---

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
* **Storage shows "No Data"?** Vitals needs the libgtop library for disk readings: `sudo apt install gir1.2-gtop-2.0` (the only step that needs sudo), then log out and back in. Setup reminds you when it's missing.
* More options: `gnome-extensions prefs Vitals@CoreCoding.com`

### 🔍 Search Light
> ⚠️ **Not available on GNOME 50 yet.** The newest Search Light release supports GNOME 48 and 49 only, so on GNOME 50 setup skips it (an already installed copy is shown as *OUT OF DATE* and not loaded). It's picked up automatically by `./install.sh --update` once a GNOME 50 release is out. Until then, GNOME's own search does the same: press `Super` and start typing.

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

## ⚙️ Installation

The easiest way is through `install.sh`, which asks about each extension directly:

```bash
./install.sh --laptop       # asks y/N for every extension
./install.sh --laptop -y    # installs all six without asking
```

Or run this module's setup yourself:

| Command | What it does |
| :--- | :--- |
| `./desktop-gnome/setup.sh` | Asks about each extension you don't have yet |
| `./desktop-gnome/setup.sh --laptop` / `--server` | The same, asking only about extensions for that kind of machine (all six are laptop-only, so `--server` asks about none) |
| `./desktop-gnome/setup.sh --all` | Installs all of them without asking |
| `./desktop-gnome/setup.sh --only vitals,blur` | Installs just these, without asking |
| `./desktop-gnome/setup.sh --list` | Lists every extension: key, where it belongs, description |

Keys for `--only`: `aatws`, `vitals`, `searchlight`, `gsconnect`, `blur`, `rounded`.

Then **log out and log back in once**: on Wayland, GNOME only picks up new extensions at login.

## 🔄 Updating

* **Installed extensions are checked, not re-downloaded blindly.** Each is compared with the version on extensions.gnome.org and downloaded again only when a newer one is out (`✅ Blur my Shell is up to date (version 81)`).
* **`./install.sh --update`** does this for the extensions installed on that laptop, without any questions. It never adds extensions you skipped.
* **Adding one later:** run `./desktop-gnome/setup.sh` again any time to add an extension you skipped.
* **GNOME version:** an extension is installed or updated only when it has a release for your GNOME version. Otherwise setup says so and skips it, instead of installing a copy GNOME won't load.
* **Settings:** box-init's settings (listed above) are applied again on every run. Other settings you change yourself are kept.
* **Offline:** installed extensions are kept as they are and the settings are still applied.
* **`--force`** (`./install.sh --update --force desktop-gnome`) downloads the installed extensions again even when they're up to date.

## 🛠️ Troubleshooting

* **An extension doesn't show up after installing:** log out and back in. Then check `gnome-extensions info <uuid> | grep State`; it should say `ACTIVE`. If it says `INACTIVE`, run `gnome-extensions enable <uuid>`.
* **Something feels slow or glitchy:** turn extensions off one by one in the **Extensions** app (or `gnome-extensions disable <uuid>`) to find which one. Blur my Shell and Rounded Window Corners are the ones that touch graphics.

## 🗑️ Uninstall

Remove one extension with `gnome-extensions uninstall <uuid>`:

| Extension | UUID |
| :--- | :--- |
| Advanced Alt-Tab | `advanced-alt-tab@G-dH.github.com` |
| Vitals | `Vitals@CoreCoding.com` |
| Search Light | `search-light@icedman.github.com` |
| GSConnect | `gsconnect@andyholmes.github.io` |
| Blur my Shell | `blur-my-shell@aunetx` |
| Rounded Window Corners | `rounded-window-corners@fxgn` |
