# 📊 Vitals: what every reading means

Vitals sits in the middle of the top bar, next to the clock, and shows four readings:

| In the top bar | Meaning | When to worry |
| :--- | :--- | :--- |
| CPU % | How busy the processor is right now | Stays near 100% while you aren't doing anything heavy |
| Memory % | How much RAM programs really use (cache not counted) | Above ~90%, and the laptop feels slow |
| Temperature | The hottest sensor in the laptop | Above ~90 °C for a long time |
| Download speed | How fast data is arriving over the network right now | — (it's information, not a warning) |

**Click it** to open a menu with every reading, grouped by section. This page explains each one in plain terms. Readings depend on the hardware, so your laptop may show fewer or a few more.

> To pin another reading to the top bar, click it in the menu (a ✓ appears); click again to remove it. To change sections, the update interval or colors, run `gnome-extensions prefs Vitals@CoreCoding.com`.

---

## 🌡️ Temperature

Laptop chips have built-in thermometers. Vitals lists each one by the name the hardware gives it:

| You may see | What it measures |
| :--- | :--- |
| `Package id 0`, `Tctl`, `Tdie`, `CPU` | The processor as a whole (Intel uses "Package", AMD uses "Tctl"/"Tdie") |
| `Core 0`, `Core 1`, … | Each processor core separately |
| `Composite`, `nvme` | The SSD (your disk) |
| `iwlwifi`, `wifi` | The Wi-Fi chip |
| `acpitz`, `pch_…`, `SODIMM` | The motherboard, the chipset, the RAM sticks |
| `Average` / `Minimum` / `Maximum` | Average, lowest and highest of all the sensors above. **Maximum** is the one shown in the top bar |

**Normal values:** 35–60 °C idle, 70–90 °C under heavy load (builds, video calls, many browser tabs). Laptops are designed to run hot. Around 95–100 °C the processor slows itself down to cool off ("thermal throttling"), so long builds take longer. Constantly high temperatures while idle usually mean blocked air vents or a runaway process (check **Processor → Usage**).

## ⚡ Voltage

Electrical voltages inside the laptop, in volts (V), named `in0`, `in1`, `Vcore` and so on. They're mainly for hardware diagnosis. As a developer you can ignore them; a stable number is all that matters.

## 🌀 Fan

Fan speed in RPM (rotations per minute). `0` means the fan is off, which is normal when the laptop is cool. Several thousand RPM means it's working hard to cool the processor. Many laptops don't report their fans at all, in which case this section is empty.

## 🧠 Memory (RAM)

RAM is the fast, temporary workspace where running programs live. Linux uses spare RAM as a cache for files, so "used" and "free" need a bit of explaining:

| Reading | Meaning |
| :--- | :--- |
| **Usage** | Share of RAM that programs really need: *Allocated ÷ Physical*. This is the number in the top bar |
| **Physical** | Total RAM installed |
| **Allocated** | RAM held by programs (browser, IDE, Docker, Slack…). Calculated as *Physical − Available* |
| **Available** | RAM that programs can get right now if they ask: truly free RAM plus cache that can be dropped instantly. **This is the number to watch**; when it gets close to zero, the laptop starts to struggle |
| **Cached** | Recently used files kept in RAM so that opening them again is instant, like a read cache in front of the disk. Linux gives this RAM back automatically the moment a program needs it, so a big number here is **good, not a problem** |
| **Free** | RAM nobody is using at all, not even for cache. It's normally small on Linux, and that's fine: unused RAM is wasted RAM. Look at *Available* instead |
| **Swap Total** | Size of the swap area: disk space used as overflow memory when RAM is full |
| **Swap Used** / **Swap Free** | How much of the swap is in use / still unused |
| **Swap Usage** | *Swap Used ÷ Swap Total*. Some swap use is normal. Lots of swap *and* low Available memory means RAM is full and the laptop pages data to the much slower disk: things freeze or stutter |

> **"Buffers"** (as shown by `free -h`) is a smaller cache for disk structures (folders, file metadata). Vitals doesn't list it separately; it behaves like *Cached* and is included in *Available*.

## ⚙️ Processor (CPU)

| Reading | Meaning |
| :--- | :--- |
| **Usage** | How busy the processor is overall, averaged over all cores. This is the number in the top bar. Short spikes are normal; staying high while idle means something is running in the background |
| **Core 0, Core 1, …** | Usage of each core. One core at 100% and the rest idle usually means a single-threaded task (one Python process, one stuck loop) |
| **Frequency** | Current average clock speed in GHz: how fast the cores are ticking right now. It goes up under load and down when idle to save power and heat |
| **Max frequency** / **Min frequency** | Fastest and slowest core at this moment |
| **Process Time** | Total time the processor has spent working since boot, averaged per core |

Optional extra readings (off by default, turn on *Include static info* in the settings): **Vendor** (Intel/AMD), **Bogomips** (a rough speed number the kernel computes at boot; not a real benchmark), **Sockets** (number of physical processor chips, 1 on a laptop), **Cache** (the processor's built-in memory cache size).

## 🖥️ System

| Reading | Meaning |
| :--- | :--- |
| **Load 1m / 5m / 15m** | "Load average": how many tasks were running or waiting for the CPU, averaged over the last 1, 5 and 15 minutes. Compare it with your number of cores: on an 8-core laptop, a load of 8 means fully busy, above 8 means tasks are queueing. 1m going up while 15m is low means something just started |
| **Threads Active** | Threads running or ready to run right now. Usually small |
| **Threads Total** | Every thread of every program, most of them sleeping and waiting for something. A few thousand is normal on a desktop |
| **Open Files** | File handles open across the whole system: files, sockets, pipes. It only matters if it keeps growing without stopping (a program leaking handles) |
| **Uptime** | Time since the laptop was last booted |
| **Kernel** | Linux kernel version (only with *Include static info*) |

## 💾 Storage

The disk (SSD), for the folder set in the settings (default `/`, the main partition):

| Reading | Meaning |
| :--- | :--- |
| **Total** | Size of the partition |
| **Used** / **Used %** | Space taken by files |
| **Free** / **Free %** | Space you can still use |
| **Reserved** | Space the system keeps back for itself (ext4 reserves about 5% for root), so the system keeps working even when the disk is "full" for normal users. That's why *Used + Free* is less than *Total* |
| **Read rate** / **Write rate** | How fast data is being read from / written to the disk right now. Big write rates during a build, an update or Docker pulls are normal |
| **Read total** / **Write total** | Everything read / written since boot |

Readings starting with **ARC** only appear with the ZFS filesystem (a RAM cache for ZFS); a normal Ubuntu install doesn't show them.

## 🌐 Network

| Reading | Meaning |
| :--- | :--- |
| `wlp…`, `wlan…` | Wi-Fi: current download and upload speed |
| `enp…`, `eth…` | Wired network (Ethernet) |
| `tun…`, `wg…` | VPN connections |
| `docker0`, `br-…`, `veth…` | Virtual networks created by Docker for containers |
| **Device** | The fastest of the connections above at this moment. *Device download* is the number in the top bar |
| **Boot** | Total downloaded / uploaded since the laptop was booted |
| **Session** | Total downloaded / uploaded since you logged in (since Vitals started) |
| **WiFi Link Quality** | Wi-Fi connection quality as a percentage. Below ~40% expect slow or dropping connections; move closer to the router |
| **WiFi Signal Level** | Wi-Fi signal strength in dBm, a negative number: closer to 0 is better. −30 is excellent, −60 good, −70 weak, −80 barely usable |
| **Public IP** | Your address as seen from the internet. **Turned off by box-init**, because it asks an outside website every minute |

## 🔋 Battery (off by default)

Turn it on with the *Battery* switch in the settings.

| Reading | Meaning |
| :--- | :--- |
| **State** | Charging, Discharging, Full or Not charging |
| **Percentage** / **Level** | Charge left, as a number / as a word (Normal, Low, Critical) |
| **Time left** | Estimated time until empty (discharging) or full (charging) |
| **Power Rate** | Power flowing in or out right now, in watts. While on battery, a high number means the laptop is working hard and draining fast |
| **Energy (now)** | Energy stored right now, in watt-hours |
| **Energy (full)** | Energy the battery holds when fully charged *today* |
| **Energy (design)** | Energy it held when new |
| **Capacity** | Battery health: *Energy (full) ÷ Energy (design)*. 100% is like new; batteries slowly lose capacity with age, and below ~70% you notice much shorter battery life |
| **Cycles** | Number of full charge cycles so far. Laptop batteries are usually rated for about 300–1000 |
| **Voltage** | Battery voltage. Diagnosis only |

## 🎮 Graphics (off by default)

Turn it on with the *GPU* switch in the settings. It shows how busy the graphics chip is (**Usage**/**Utilization**), its memory (**Memory Used/Total**), **Temperature**, **Frequency** and, for NVIDIA cards, **Power** and video **Encoder/Decoder** use. On most work laptops the graphics chip is part of the processor, and it only matters for games, video work or local AI models.
