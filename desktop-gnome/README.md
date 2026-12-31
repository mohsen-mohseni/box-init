# 🖥️ Ubuntu Desktop & Dual-Monitor Setup

Tools for the GNOME desktop and for managing windows on a dual-monitor setup, with no `sudo` required.

## ✨ Features
* **Smart `Alt + Tab`:** installs and enables the **Advanced Alt-Tab Window Switcher (AATWS)** extension from the official GNOME API into the user directory (`~/.local/share/gnome-shell/extensions`), so switching only cycles through the windows on the current monitor.
* **System monitor in the top bar:** installs and enables **Vitals** in the middle of the top bar (next to the clock), showing CPU use, memory use, the hottest temperature sensor and download speed in the top bar. Click it for everything else (each CPU sensor, fans, disks, upload speed, battery). The public-IP lookup, which contacts an outside website every minute, is turned off. Change what's shown with `gnome-extensions prefs Vitals@CoreCoding.com`. **What every reading means, in plain terms: [VITALS.md](./VITALS.md).**
* **Optional terminal animations:** if the `pipes-sh` and `cava` packages are installed (see the prerequisites in the root README), the `/usr/games/pipes` (or `pipe`) and `cava` commands are available.

## ⚙️ Installation
```bash
./setup.sh
```
Then log out and log back in once: on Wayland, GNOME only picks up new extensions at login.
