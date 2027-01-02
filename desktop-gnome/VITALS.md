# 📊 Vitals: what every reading means

[← desktop-gnome](./README.md)

Vitals sits in the middle of the top bar, next to the clock. This guide follows its menu row by row, so you can look up any line you see. It's written for developers, not hardware specialists.

* [How to read the menu](#-how-to-read-the-menu)
* [Temperature](#️-temperature) · [Voltage](#-voltage) · [Fan](#-fan)
* [Memory](#-memory) · [Processor](#️-processor) · [System](#️-system) · [Storage](#-storage)
* [Network](#-network) · [Battery](#-battery-off-by-default) · [Graphics](#-graphics-off-by-default)
* [Quick troubleshooting](#-quick-troubleshooting)

---

## 🧭 How to read the menu

**The top bar** shows four readings, set by box-init:

| In the top bar | Comes from | Meaning |
| :--- | :--- | :--- |
| CPU % | Processor → *Usage* | How busy the processor is right now |
| Memory % | Memory → *Usage* | How much RAM programs really need (file cache not counted) |
| Temperature | Temperature → *Maximum* | The hottest sensor in the laptop |
| Download speed | Network → *Device rx* | How fast data is arriving right now, on the busiest connection |

**Click the top bar** to open the menu. Each section (Temperature, Memory, Network, …) is a group you can open with the `⌄` arrow. The value on the section's own line is a summary; for example the *Network* line shows the current download speed.

**Symbols in the menu:**

| Symbol | Meaning |
| :--- | :--- |
| `✓` before a row | This row is pinned to the top bar. **Click any row** to pin or unpin it |
| `↓` | Incoming data (download, **rx** = *receive*) |
| `↑` | Outgoing data (upload, **tx** = *transmit*) |
| `⇅` | Both directions, or a value that isn't about direction |

**Units:**

| Unit | Meaning |
| :--- | :--- |
| `B/s`, `KB/s`, `MB/s` | Speed: bytes, kilobytes, megabytes **per second** (1 KB = 1000 bytes). Rows that end in `/s` are live speeds |
| `KB`, `MB`, `GB` | Amounts: how much in total, not per second. Vitals counts 1 GB = 1000 MB, so 16 GiB of RAM shows as about 17.2 GB |
| `°C` | Degrees Celsius |
| `GHz` | Billions of processor clock ticks per second |
| `RPM` | Fan rotations per minute |
| `W`, `Wh` | Watts (power right now), watt-hours (stored energy) |
| `dBm` | Wi-Fi signal strength: a negative number, closer to 0 is stronger |

Values refresh every 5 seconds. To change what's shown, the refresh interval, units or colors, run `gnome-extensions prefs Vitals@CoreCoding.com`.

---

## 🌡️ Temperature

Laptop chips have built-in thermometers. Vitals lists each by the name the hardware reports, so the rows differ between laptops. An example from an Intel laptop:

```
🌡 Temperature              62 °C
     Package id 0           62 °C
     Core 0                 58 °C
     Core 1                 61 °C
     Composite              41 °C
     iwlwifi_1              45 °C
     acpitz                 50 °C
     Average                53 °C
     Minimum                41 °C
     Maximum                62 °C
```

| Row | What it measures | Notes |
| :--- | :--- | :--- |
| `Package id 0` (Intel), `Tctl` / `Tdie` (AMD), `CPU` | The processor as a whole | The most important one. It rises within seconds when you start a build |
| `Core 0`, `Core 1`, … | Each processor core | A core that's much hotter than the others is running a heavy single-threaded task |
| `Composite`, `Sensor 1`, `nvme` | The SSD (your disk) | 30–50 °C is normal; above ~70 °C the SSD slows itself down |
| `iwlwifi_1`, `wifi` | The Wi-Fi chip | Rises with heavy downloads |
| `acpitz` | A motherboard sensor reported by the firmware | Often a rough or fixed value; safe to ignore |
| `pch_…` | The chipset (the hub between processor, USB and disks) | 40–70 °C is normal |
| `SODIMM`, `spd5118` | The RAM sticks | Usually 35–60 °C |
| `x86_pkg_temp`, `thinkpad`, `dell_smm`, … | Vendor-specific duplicates of the above | Same meaning as the processor or motherboard rows |
| **Average** | Average of all sensors | — |
| **Minimum** | The coolest sensor | — |
| **Maximum** | The hottest sensor | **Shown in the top bar** |

**Normal ranges for the processor:**

| Temperature | What it means |
| :--- | :--- |
| 35–60 °C | Idle or light work |
| 60–90 °C | Heavy work (builds, Docker, video calls, many browser tabs). Laptops are designed for this |
| 95–100 °C | The processor slows itself down to cool off ("thermal throttling"): builds and tests take longer |

If it's high while you're doing nothing, a process is probably burning CPU (check **Processor → Usage** and `btop`), or the air vents are blocked.

## ⚡ Voltage

```
⚡ Voltage
     in0                    1.02 V
     Vcore                  0.85 V
```

Electrical voltages inside the laptop, named by the hardware (`in0`, `in1`, `Vcore`, `+3.3V`, …). They're for hardware diagnosis only: as a developer you can ignore them. Many laptops show nothing here.

## 🌀 Fan

```
🌀 Fan
     cpu_fan                2400 RPM
```

| Reading | Meaning |
| :--- | :--- |
| `0 RPM` | The fan is off. Normal when the laptop is cool; many laptops stop the fan when idle |
| `2000–3500 RPM` | Normal cooling under load |
| `4500+ RPM` | Working hard: the processor is hot. Loud fan while idle = something is using the CPU |

Many laptops don't report their fans at all, so this section can be empty.

---

## 🧠 Memory

RAM is the fast, temporary workspace where running programs live. Linux also uses spare RAM to cache files, which is why there are several "used" and "free" numbers.

```
🧠 Memory                   41 %
     Usage                  41 %
     Physical               16.6 GB
     Available              9.8 GB
     Allocated              6.8 GB
     Cached                 5.1 GB
     Free                   2.3 GB
     Swap Total             4.3 GB
     Swap Free              4.1 GB
     Swap Used              0.2 GB
     Swap Usage             5 %
```

| Row | What it is | How to read it |
| :--- | :--- | :--- |
| **Usage** | *Allocated ÷ Physical*: the share of RAM programs really need | **Shown in the top bar.** Under 70%: plenty of room. Above 90%: the laptop will start to slow down |
| **Physical** | Total RAM installed | Fixed. 16 GiB shows as ~17.2 GB (Vitals counts in thousands) |
| **Available** | RAM a program can get right now: truly free RAM plus cache that can be dropped instantly | **The number to watch.** When it gets close to zero, the system starts swapping or killing programs |
| **Allocated** | RAM held by programs: browser, IDE, Docker containers, Slack… Calculated as *Physical − Available* | The real "used" memory. A big jump means a program just grew |
| **Cached** | Files recently read from disk, kept in RAM so opening them again is instant, like a read cache in front of a database | A big number is **good, not a problem**: Linux gives this RAM back immediately when a program needs it |
| **Free** | RAM nobody uses at all, not even for cache | Normally small on Linux, and that's fine: unused RAM is wasted RAM. Don't judge by this number |
| **Swap Total** | Size of swap: a disk area used as overflow memory when RAM is full | Fixed size, set when the system was installed |
| **Swap Free** | Swap not in use | — |
| **Swap Used** | Swap in use | A little is normal: Linux parks memory that hasn't been touched for hours there |
| **Swap Usage** | *Swap Used ÷ Swap Total* | Growing quickly **while Available is low** = RAM is full and data is being moved to the much slower disk. Expect freezes and stutters. Close something heavy (often the browser or Docker) |

> **Why is "Cached + Allocated + Free" more than Physical?** Some cached memory is also counted as allocated (shared memory, files programs hold open). Use *Available* and *Usage*; they already account for it.
>
> **Where are "buffers"?** `free -h` shows a *buff/cache* column. Buffers are a small cache for disk structures (folder listings, file metadata). Vitals doesn't list them separately: they behave like *Cached* and are included in *Available*.

## ⚙️ Processor

```
⚙ Processor                12 %
     Usage                  12 %
     Core 0                 9 %
     Core 1                 31 %
     …
     Frequency              2.1 GHz
     Max frequency          3.9 GHz
     Min frequency          0.8 GHz
     Process Time           1h 12m
```

| Row | What it is | How to read it |
| :--- | :--- | :--- |
| **Usage** | How busy the processor is overall, averaged over every core, during the last 5 seconds | **Shown in the top bar.** Short spikes are normal (opening an app, a test run). Staying high while idle means something runs in the background |
| **Core 0, Core 1, …** | Usage of each core (each "logical core", so 8 cores with hyper-threading show 16 rows) | **One core at 100% and the rest idle** = a single-threaded task is the bottleneck: one Python process, a stuck loop, a single-threaded build step. All cores high = a parallel job (compiling, `pytest -n auto`, Docker builds) |
| **Frequency** | Current average clock speed of the cores | It changes all the time: low when idle to save power, high under load. Low frequency **while** the processor is busy and hot = thermal throttling |
| **Max frequency** | The fastest core right now | The "boost" speed when one core works hard |
| **Min frequency** | The slowest core right now | Idle cores drop very low; that's normal |
| **Process Time** | Total time the processor has spent working since boot, averaged per core | Compare with *System → Uptime*: a small share means the laptop is mostly idle |

Optional rows, off by default (turn on *Include static info* in the settings):

| Row | Meaning |
| :--- | :--- |
| **Vendor** | Processor maker: `GenuineIntel` or `AuthenticAMD` |
| **Bogomips** | A rough speed number the kernel computes at boot. Not a real benchmark; ignore it |
| **Sockets** | Number of physical processor chips: 1 on every laptop |
| **Cache** | Size of the processor's own built-in memory cache (separate from RAM) |

## 🖥️ System

```
🖥 System                   1.4
     Load 1m                1.4
     Load 5m                0.9
     Load 15m               0.7
     Threads Active         2
     Threads Total          1630
     Open Files             14208
     Uptime                 3d 4h 12m
```

| Row | What it is | How to read it |
| :--- | :--- | :--- |
| **Load 1m / 5m / 15m** | "Load average": the average number of tasks running or waiting for the processor over the last 1, 5 and 15 minutes | Compare with your number of cores (the number of *Core* rows): **load = cores** means fully busy, **load > cores** means tasks wait in a queue and everything feels slow. *1m* high while *15m* low = something just started; all three high = it has been busy for a while |
| **Threads Active** | Threads running or ready to run at this instant | Usually small (1–5) |
| **Threads Total** | Every thread of every program, most of them sleeping and waiting for input | A few thousand is normal on a desktop. Steady growth over hours = a program leaking threads |
| **Open Files** | File handles open across the whole system: files, network sockets, pipes | Only matters if it keeps climbing without stopping (a program not closing files or connections) |
| **Uptime** | Time since the laptop was last booted (`d` days, `h` hours, `m` minutes) | Very long uptimes mean kernel updates are waiting for a restart |
| **Kernel** | Linux kernel version (only with *Include static info*) | — |

## 💾 Storage

For the partition set in the settings (default `/`, the main partition):

```
💾 Storage                  140 GB
     Total                  510 GB
     Used                   344 GB
     Reserved               26 GB
     Free                   140 GB
     Used %                 71%
     Free %                 29%
     Read rate              1.2 MB/s
     Write rate             380 KB/s
     Read total             28.4 GB
     Write total            19.1 GB
```

| Row | What it is | How to read it |
| :--- | :--- | :--- |
| **Total** | Size of the partition | Fixed |
| **Used** / **Used %** | Space taken by files | Above ~90%, clean up: Docker images (`docker system prune`), old logs, caches (`~/.cache`) |
| **Reserved** | Space kept back for the system (ext4 keeps about 5% for root), so the system still works when the disk is "full" for normal users | This is why *Used + Free* is less than *Total* |
| **Free** / **Free %** | Space you can still use | Less than a few GB left = builds, Docker and updates start failing |
| **Read rate** | How fast data is being read from the disk right now | High during app start-up, searches over many files, Docker builds |
| **Write rate** | How fast data is being written right now | High during installs, updates, `docker pull`, big downloads, heavy swapping |
| **Read total** / **Write total** | Everything read / written since boot | Information only |

Rows starting with **ARC** (*ARC Current*, *ARC Target*, *ARC Maximum*) only appear with the ZFS filesystem: they describe ZFS's own RAM cache. A normal Ubuntu install doesn't show them.

---

> **Storage shows "No Data"?** Vitals reads disk space through the *libgtop* library, which some Ubuntu installs don't include. Install it once (this one step needs sudo), then log out and back in:
> ```bash
> sudo apt install gir1.2-gtop-2.0
> ```

## 🌐 Network

Every network connection on the laptop appears twice: `rx` (incoming, `↓`) and `tx` (outgoing, `↑`). Rows ending in `/s` are **live speeds**; rows in `MB`/`GB` are **totals**.

```
⇅ Network                   14 KB/s
   ↓ Boot rx                108.6 MB
   ↑ Boot tx                18.8 MB
   ↓ br-a776ff9d9cb8 rx     0 B/s
   ↑ br-a776ff9d9cb8 tx     0 B/s
   ↓ cscotun0 rx            192 B/s
   ↑ cscotun0 tx            89 B/s
 ✓ ↓ Device rx              14 KB/s
   ↑ Device tx              1 KB/s
   ↓ docker0 rx             0 B/s
   ↑ docker0 tx             0 B/s
   ⇅ lo                     4.5 MB
   ↓ Session rx             85.9 MB
   ↑ Session tx             5.6 MB
   ⇅ WiFi Link Quality      88%
   ⇅ WiFi Signal Level      -48
   ↓ wlp0s20f3 rx           14 KB/s
   ↑ wlp0s20f3 tx           1 KB/s
```

### Your connections (one pair of rows each)

The name tells you what kind of connection it is:

| Name looks like | What it is | Example above |
| :--- | :--- | :--- |
| `wlp…`, `wlan0` | **Wi-Fi.** `wl` = wireless, `p0s20f3` = where the chip sits inside the laptop | `wlp0s20f3`: 14 KB/s down, 1 KB/s up |
| `enp…`, `eth0` | **Wired** network (Ethernet cable or USB-C dock) | — |
| `cscotun0` | **Cisco AnyConnect / Secure Client VPN.** Traffic to the company network goes through it | `cscotun0`: a little traffic, the VPN is connected |
| `tun0`, `wg0`, `ppp0` | Other VPNs (OpenVPN, WireGuard, …) | — |
| `docker0` | Docker's default network, used by containers started with plain `docker run` | `0 B/s`: no container is talking right now |
| `br-a776ff9d9cb8` | A Docker network created by **docker compose** (one per project; the hex part is the network's ID) | `0 B/s`: that project's containers are idle or stopped |
| `veth…` | The virtual cable of one running container (one per container, created and removed with it) | — |
| `lo` | **Loopback**: traffic between programs on the laptop itself (`localhost`, `127.0.0.1`), for example your browser talking to a local dev server. It never leaves the laptop | Shown as **one total** (`4.5 MB` since boot), not as a speed, because incoming and outgoing are the same thing |

> **Some traffic is counted twice.** While the VPN is on, the same data passes through `cscotun0` *and* the Wi-Fi (encrypted). Likewise, a container downloading something shows up on its Docker network (`docker0` / `br-…`) *and* on the Wi-Fi. So the *Boot* and *Session* totals below are higher than what really went over the air.

### Summary rows

| Row | What it is | How to read it |
| :--- | :--- | :--- |
| **Device rx** / **Device tx** | The busiest connection's current download / upload speed | **Device rx is shown in the top bar** (the `✓`). Not a sum: the highest single connection right now |
| **Boot rx** / **Boot tx** | Total downloaded / uploaded since the laptop was booted, over all connections (except `lo`) | Information: how much data you've used since boot |
| **Session rx** / **Session tx** | Total downloaded / uploaded since Vitals started counting: normally since you logged in. It starts from zero again when you log out and back in, or when Vitals is turned off and on | How much data you've used today, roughly. Unlike *Boot*, a reboot isn't needed to reset it |

### Why the top bar and the menu show different speeds

* **The top bar shows one connection, not a sum.** It shows *Device rx*: the busiest connection's speed at that moment. With the VPN on, the Wi-Fi (`wlp…`) and the VPN (`cscotun0`) carry the same data, so adding them up would count it twice.
* **Speeds change every few seconds.** Vitals measures every 5 seconds. The top bar and the menu show the latest measurement, so if you glance at the top bar and open the menu a moment later, you're comparing two different moments (for example 300 B/s, then 744 B/s).
* **Small numbers are normal when idle.** A few hundred bytes per second is background traffic (chat apps, the VPN's keep-alive). A real download shows KB/s or MB/s.

### Wi-Fi quality (only on Wi-Fi)

| Row | What it is | How to read it |
| :--- | :--- | :--- |
| **WiFi Link Quality** | Connection quality as a percentage, as reported by the Wi-Fi chip | 70–100%: good. 40–70%: OK. Below 40%: expect slow speeds and drops |
| **WiFi Signal Level** | Signal strength in dBm (always negative) | `-30` excellent (next to the router), `-50` very good, `-60` good, `-70` weak, `-80` barely usable. **-48 above = very good** |

### Public IP (off)

**Public IP** would show your address as seen from the internet. box-init turns it off, because Vitals asks an outside website for it every minute.

---

## 🔋 Battery (off by default)

Turn it on with the *Battery* switch in the settings.

```
🔋 Battery                  -8.4 W
     State                  Discharging
     Percentage             76 %
     Level                  Normal
     Time left              3h 41m
     Power Rate             -8.4 W
     Energy (now)           42.1 Wh
     Energy (full)          55.3 Wh
     Energy (design)        57.0 Wh
     Capacity               97 %
     Cycles                 212
     Voltage                12.3 V
```

| Row | What it is | How to read it |
| :--- | :--- | :--- |
| **State** | `Charging`, `Discharging`, `Full` or `Not charging` | `Not charging` while plugged in is normal when a charge limit is set (often 80%, to protect the battery) |
| **Percentage** | Charge left | — |
| **Level** | The same as a word: `Normal`, `Low`, `Critical` | — |
| **Time left** | Estimated time until empty (discharging) or full (charging) | It jumps around with load; trust the trend, not the exact number |
| **Power Rate** | Power flowing in (`+`, charging) or out (`-`, on battery) right now, in watts | On battery: 5–10 W light work, 20 W+ heavy (builds, video calls). It's the best "how fast am I draining" number |
| **Energy (now)** | Energy stored right now | *Energy (now) ÷ Power Rate* ≈ hours left |
| **Energy (full)** | Energy the battery holds when fully charged *today* | Shrinks slowly as the battery ages |
| **Energy (design)** | Energy it held when new | Fixed |
| **Capacity** | Battery health: *Energy (full) ÷ Energy (design)* | 100% = like new. Below ~70% you'll notice much shorter battery life |
| **Cycles** | Full charge cycles so far | Laptop batteries are usually rated for 300–1000 cycles |
| **Voltage** | Battery voltage | Diagnosis only |

## 🎮 Graphics (off by default)

Turn it on with the *GPU* switch in the settings. On most work laptops the graphics chip is built into the processor; it matters for games, video editing, many external monitors or local AI models.

| Row | Meaning |
| :--- | :--- |
| **Usage** / **Utilization** | How busy the graphics chip is |
| **Memory Used** / **Memory Total** / **Memory Usage** | Video memory in use / installed / share in use (dedicated graphics cards only) |
| **Temperature**, **Memory Temperature**, **Temperature Limit** | Chip temperature, video memory temperature, the temperature where it slows down |
| **Frequency**, **Memory Frequency** | Current clock speeds |
| **Power**, **Average Power**, **Power Limit** | Power use now / on average / maximum allowed (NVIDIA) |
| **Encoder / Decoder Utilization** | Hardware video encoding and decoding: video calls, screen recording, playing videos |
| **Fan** | The graphics card's own fan (dedicated cards) |
| **Refresh Rate** | How many times per second the screen is redrawn (e.g. 60 Hz) |
| **Vendor**, **Driver Version**, **Link Speed**, **Device ID**, … | Hardware details for diagnosis |

---

## 🩺 Quick troubleshooting

| You notice | Look at | Likely cause / what to do |
| :--- | :--- | :--- |
| Everything is slow | Memory → *Available*, *Swap Usage* | RAM is full: close the browser tabs or containers you don't need |
| Everything is slow, memory is fine | System → *Load*, Processor → *Core* rows | Load above the core count: a heavy job is running (`btop` shows which) |
| Fan loud while idle | Processor → *Usage*, Temperature → *Maximum* | A background process (an indexer, a stuck script, a browser tab) |
| Builds slower than usual | Temperature → *Package*, Processor → *Frequency* | Hot processor with a low frequency = thermal throttling: let it cool, clear the vents |
| Downloads slow | Network → *WiFi Signal Level*, *WiFi Link Quality* | Weak Wi-Fi: move closer to the router or use a cable |
| Can't reach company servers | Network → `cscotun0` rows | The rows disappear when the VPN is disconnected |
| Disk full errors | Storage → *Free* | Clean Docker (`docker system prune`), `~/.cache`, old downloads |
| Storage shows "No Data" | — | The libgtop library is missing: `sudo apt install gir1.2-gtop-2.0`, then log out and back in |
| Battery drains fast | Battery → *Power Rate*, Processor → *Usage* | A busy program, or high screen brightness |
