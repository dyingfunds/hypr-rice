# dwm-style Hyprland rice

![desktop](preview/desktop.png)

A dwm/OpenIndiana-inspired Hyprland setup: flat gray windows with thin light borders over a landscape wallpaper. No animations, rounding, blur or shadows. dwm master layout and keybinds, a dwm-like Waybar with Roman-numeral tags, and matching lock screen, launcher and notifications, all in **Nimbus Mono PS Bold** on `#222222 / #444444 / #bbbbbb / #eeeeee`.

Built on **CachyOS** (Arch-based) with **Hyprland 0.57.2** on a 1920×1080 ThinkPad.

This file holds everything: the install steps, notes for AI agents, and (in the appendix) the full text of every config file. The real files sit next to it in `home/`, laid out exactly as they go under `$HOME`.

---

## Quick install (Arch / CachyOS)

```bash
tar xzf hypr-rice.tar.gz
cd hypr-rice
./install.sh
```

The script:
1. installs every package in `packages.txt` with `pacman --needed`, and lists any your repos don't have (get those from the AUR);
2. clones and builds the **Quill** terminal from <https://github.com/dyingfunds/Quill> into `~/.local/bin/quill` (needs Rust; the script installs `rust` if `cargo` is missing);
3. copies everything in `home/` into `$HOME`. Any file it would overwrite is moved to `~/.rice-backup-<date>/` first;
4. replaces the original machine's home path (`/home/ace`) in `fuzzel.ini` and its hostname (`meow`) in `hyprlock.conf` with yours, and enables `hyprpolkitagent`.

Then log out and choose the Hyprland session. Options: `--no-packages` and `--no-quill`.

## Manual install

1. Install the packages in `packages.txt`.
2. Build Quill: `git clone https://github.com/dyingfunds/Quill && cd Quill && ./install.sh`
3. Copy `home/` into your home folder: `cp -r home/. ~/`
4. In `~/.config/fuzzel/fuzzel.ini`, change `terminal=/home/ace/.local/bin/quill -e` to your own home path.
5. Optional: in `~/.config/hypr/hyprlock.conf`, change `$USER@meow` to your hostname.
6. `mkdir -p ~/Pictures/Screenshots` (the Print key saves there).
7. Optional: `chsh -s /usr/bin/fish`

## Void Linux

Void has no official Hyprland package. The community repo [Makrennel/hyprland-void](https://github.com/Makrennel/hyprland-void) has **Hyprland 0.49**, which can't read the Lua config. The `void/` folder has the same rice ported to the classic `hyprland.conf` syntax, plus a Void installer:

```bash
tar xzf hypr-rice.tar.gz     # or: git clone https://github.com/dyingfunds/hypr-rice
cd hypr-rice
./void/install.sh
```

`void/install.sh`:
1. adds the hyprland-void xbps repo for your architecture (x86_64/aarch64, glibc/musl). xbps asks you to accept its signing key;
2. installs everything in `void/packages.txt` with `xbps-install`;
3. enables the `dbus` and `elogind` runit services (`loginctl lock-session` and seat access need them);
4. links the WirePlumber and pipewire-pulse configs into `/etc/pipewire/pipewire.conf.d/`, so the `pipewire` that Hyprland starts brings up audio;
5. runs the shared `install.sh --no-packages`: Quill, dotfiles, wallpapers, path fixes;
6. installs `void/hyprland.conf` as `~/.config/hypr/hyprland.conf`, removes `hyprland.lua`, and adds `~/.config/hypr/scripts/cycle-windows.sh`;
7. unpacks the bundled `capitaine-cursors` theme into `~/.local/share/icons` (not packaged on Void; LGPL-3, license in `void/extras/`);
8. installs the [pure](https://github.com/pure-fish/pure) fish prompt into `~/.config/fish` (not packaged on Void).

Then reboot once, log in on a TTY and run `dbus-run-session Hyprland`. Use `--no-packages` to skip steps 1–4 and `--no-quill` to skip building Quill.

How the Void config differs from the Lua one:

| Lua (0.57) | Void (`void/hyprland.conf`, 0.49) |
|---|---|
| `systemctl --user start hyprpolkitagent` | starts the agent binary directly (`/usr/libexec/hyprpolkitagent`) |
| power menu uses `systemctl suspend/reboot/poweroff` | `void/install.sh` switches it to `loginctl` (elogind) |
| audio started by systemd user services | `exec-once = pipewire` |
| keyring started by systemd/D-Bus | `exec-once = gnome-keyring-daemon --start --components=secrets` |
| Alt+Tab is a Lua function | `scripts/cycle-windows.sh` (hyprctl + jq), same order and behavior |
| `hl.env("PATH", ...)` adds `~/.local/bin` | not needed: the terminal is called by full path, and fish adds `~/.local/bin` |
| — | `env = XCURSOR_THEME,capitaine-cursors` so the cursor matches outside GTK apps |

Everything else matches: look, gaps, colors, window rules and every keybind. All option, dispatcher and window-rule names were checked against Hyprland's v0.49.0 source. It hasn't been booted on a real Void machine yet, so report anything that's off.

On Void, the fish `update`/`mirror`/`cleanup` abbreviations still call pacman. Change them to `sudo xbps-install -Su` and `sudo xbps-remove -Oo` if you use them.

## Bootloader look (Limine)

<img src="bootloader/limine-theme/wallpaper.png" width="600" alt="Boot menu wallpaper: cream paper with a hand-drawn blue and red illustration">

The boot menu matches the rice's illumos/OpenIndiana theme: cream `#F7EED7` background, dark gray `#333333` text and highlights, the Terminus 8×16 bitmap font, no branding line, no help text, and the illustration above. It's for the **Limine** bootloader (version 8 or newer; CachyOS uses Limine by default). GRUB and systemd-boot can't use it.

```bash
sudo ./bootloader/install.sh
```

The script:
1. finds `limine.conf` (in `/boot`, `/boot/limine`, `/boot/EFI/limine`, `/efi` or `/boot/efi`; or set `LIMINE_CONF=/path/to/limine.conf`);
2. backs it up as `limine.conf.pre-rice-<date>`;
3. adds the settings from `bootloader/theme.conf` at the top, and turns off (comments out) any of the same global settings you already had, such as CachyOS's own wallpaper and colors;
4. copies `wallpaper.png` and `terminus-8x16.bin` into `limine-theme/` on the same partition as `limine.conf`, which is where `boot():/` points.

Your boot entries are never touched, and running it again changes nothing. `sudo ./bootloader/install.sh --remove` takes the theme out and turns your old settings back on.

Manual install: copy `bootloader/limine-theme/` next to your `limine.conf`, paste `bootloader/theme.conf` at the top of `limine.conf` above the first `/` entry, and delete or comment out any duplicate `wallpaper:`, `term_*`, `backdrop:` or `interface_*` lines.

Notes:
- The wallpaper is 1920×1080 and set to `stretched`, so other screen sizes stretch it. The framed "Welcome to CachyOS" box is part of the image, so it shows on any distro. Edit `wallpaper.png` to change it.
- The original machine also has `timeout: 5`, `default_entry: 2` and `remember_last_entry: yes`. Those are boot behavior, not looks, so the script doesn't set them.
- Terminus is under the SIL Open Font License.

## What's in the bundle

| Path (under `home/`) | What it does |
|---|---|
| `.config/hypr/hyprland.lua` | Main Hyprland config, written in **Lua** (Hyprland ≥ 0.57). Look, keybinds, autostart, window rules, Alt+Tab script |
| `.config/hypr/hyprlock.conf` | Lock screen: blurred `hills.jpg`, big clock, flat square password box |
| `.config/waybar/` | dwm-style bar: tags I–IX with dwm's occupied-tag squares, `[]=` layout symbol, window class, system tray (Blueman Bluetooth), volume, wifi, battery, clock, and a ⏻ power button |
| `.config/waybar/scripts/power-menu.sh` | Power menu opened by the ⏻ button: lock, suspend, logout, reboot, shutdown (shown with fuzzel) |
| `.config/fuzzel/fuzzel.ini` | Super+P launcher: centered dmenu-style list, no icons |
| `.config/mako/config` | Notifications in the bar colors |
| `.config/foot/foot.ini` | st look-alike terminal (fallback; the rice uses Quill) |
| `.config/quill/config.toml` | Quill terminal settings ("Blush" theme, beam cursor, blade trail) |
| `.config/fish/config.fish` | Fish setup: pure prompt, catppuccin-mocha colors, eza aliases, pacman abbreviations, `!!`/`!$` |
| `.config/fish/conf.d/hypr-rice.fish` | In Hyprland only: OpenIndiana-style prompt `(user /current/dir) ` |
| `.config/fastfetch/` | `config.jsonc` (bunny logo + specs, shown in the screenshot), `rice.jsonc` (minimal OpenIndiana-style, `fastfetch -c rice`), `bunny.txt` |
| `.config/gtk-3.0`, `gtk-4.0`, `.gtkrc-2.0`, `xsettingsd/` | Breeze Dark GTK theme, breeze-dark icons, capitaine cursors, Noto Sans 10 |
| `.config/qt6ct/qt6ct.conf` | Qt apps (Dolphin) in Breeze with the dark palette, no Plasma needed |
| `.config/micro/`, `.config/btop/` | Editor (catppuccin-macchiato) and system monitor configs |
| `Pictures/Wallpapers/hills.jpg` | **The wallpaper in use** (swaybg + hyprlock) |
| `Pictures/Wallpapers/plaid-carnations.png`, `wallhaven-r7yj8j.jpg` | Spare wallpapers that were also on the machine |
| `preview/desktop.png` | Screenshot of the finished rice |
| `bootloader/` (outside `home/`) | Limine boot menu theme: `theme.conf`, wallpaper, Terminus font, `install.sh` |
| `void/` (outside `home/`) | Void Linux support: `hyprland.conf` for Hyprland 0.49, `scripts/cycle-windows.sh`, `packages.txt`, `install.sh`, bundled cursor theme |

## Keybinds

`Super` is the mod key, as in dwm.

| Keys | Action |
|---|---|
| Super+Return / Super+Shift+Return | Quill terminal |
| Super+P | fuzzel (installed apps) |
| Super+Shift+P | wmenu-run (any command, dmenu style) |
| Super+E | Dolphin |
| Super+C / Super+Shift+C | Close window |
| Super+Shift+Q | Quit Hyprland |
| Super+Shift+L | Lock (hyprlock) |
| Super+J / K | Focus next / previous window |
| Super+Shift+J / K | Swap with next / previous |
| Super+H / L | Shrink / grow master area |
| Super+Z | Swap focused window with master |
| Super+I / D | Add / remove a master |
| Super+Shift+Space | Toggle floating |
| Super+F | Fullscreen |
| Super+B | Show/hide Waybar |
| Super+1…9 | Go to tag |
| Super+Shift+1…9 | Send window to tag |
| Super+Tab | Previous tag |
| Alt+Tab / Alt+Shift+Tab | Cycle windows on the current tag only |
| Super+Left drag / Right drag | Move / resize window |
| Print / Shift+Print | Screenshot whole screen / region to `~/Pictures/Screenshots` |
| Volume, mic, brightness keys | wpctl / brightnessctl |
| Click ⏻ in the bar | Power menu: lock / suspend / logout / reboot / shutdown |

## Palette and fonts

| Role | Value |
|---|---|
| Bar, lock box, launcher, notification background | `#222222` |
| Text | `#eeeeee` |
| Active border, selected tag, selection | `#bbbbbb` |
| Inactive border, hover | `#444444` |
| foot terminal background / foreground | `#3a3a3a` / `#e6e6e6` |
| UI font | Nimbus Mono PS Bold (package `gsfonts`) |
| Icon font | MesloLGL Nerd Font Propo (`ttf-meslo-nerd`) |
| GTK/Qt font | Noto Sans 10 |
| Gaps | 14 px inner, 34 px outer; 2 px borders |

## Things to adjust on a different machine

- **Hyprland version.** `hyprland.lua` uses the Lua config API (`hl.config`, `hl.bind`, `hl.dsp.*`) from Hyprland **0.57**. Older Hyprland only reads `hyprland.conf` and will ignore this file. Use `void/hyprland.conf` instead: it is the same rice in the classic syntax, checked against 0.49 (see "Void Linux"); copy it plus `void/scripts/` into `~/.config/hypr/`.
- **Waybar network/battery.** `config.jsonc` hard-codes `"interface": "wlan0"` and `"bat": "BAT0"`. Check yours with `ip link` and `ls /sys/class/power_supply`, or delete those two lines so Waybar picks one itself.
- **Monitor.** `hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })`: change `scale` for HiDPI screens.
- **Bar vertical centering** in `style.css` was tuned by eye for Nimbus Mono PS at 13 px on a 1080p screen.
- **Not CachyOS?** `cachyos-fish-config` (the "done" notifications) is CachyOS-only. In this bundle `config.fish` only sources it when it exists, so it's safe to skip. The `update`/`mirror` abbreviations call `cachyos-rate-mirrors`.
- **Keyboard layout** is `us` in the `input` block of `hyprland.lua`.
- **Default browser.** The original used Helium; it isn't part of the rice and isn't included.
- `gtk-3.0/settings.ini` loads `colorreload-gtk-module` and `window-decorations-gtk-module` from KDE's `kde-gtk-config`. Without it GTK prints a harmless warning; delete the `gtk-modules=` line to silence it.

## Notes for an AI agent reproducing this

- Treat `home/` as the source of truth: copy it 1:1 into `$HOME`. The appendix below is the same content for reading, not a second copy to apply.
- Run `./install.sh` if the target runs Arch or CachyOS, or `./void/install.sh` on Void Linux.
- The boot menu theme is separate and optional: `sudo ./bootloader/install.sh`, only if the machine boots with Limine. Never copy the original `limine.conf` entries; they hold that machine's disk UUID. On another distro, map the names in `packages.txt` to that distro's packages and follow "Manual install". Hyprland ≥ 0.57 is required (see above).
- After copying, the only path to fix is `/home/ace` → the real `$HOME` in `~/.config/fuzzel/fuzzel.ini`. `hyprland.lua` already builds paths with `os.getenv("HOME")`.
- The main terminal is **Quill** (`~/.local/bin/quill`), a small Rust terminal built from GitHub. If it can't be built, set `local terminal = "foot"` in `hyprland.lua` and `terminal=foot -e` in `fuzzel.ini`. `foot.ini` is already styled to match.
- Autostart is in the `hl.on("hyprland.start", ...)` block: waybar, swaybg, mako, swayidle (locks before sleep), hyprpolkitagent.
- To check the result, compare with `preview/desktop.png`: flat gray 23 px top bar, Roman-numeral tags, `[]=`, window class; square windows with 2 px `#bbbbbb` borders and wide gaps; no animations.
- Leave out: secrets, keyrings, browser profiles. None are in this bundle.

---

# Appendix: full text of every config file

Wallpapers, the screenshot, GTK button SVGs, the bundled cursor theme, and micro's bundled colorschemes/syntax files are in the archive but not printed here. The Void config and Alt+Tab script come last.

## `~/.config/btop/btop.conf`

````ini
#? Config file for btop v.1.4.8

#* Name of a btop++/bpytop/bashtop formatted ".theme" file, "Default" and "TTY" for builtin themes.
#* Themes should be placed in "../share/btop/themes" relative to binary or "$HOME/.config/btop/themes"
color_theme = "Default"

#* If the theme set background should be shown, set to False if you want terminal background transparency.
theme_background = true

#* Sets if 24-bit truecolor should be used, will convert 24-bit colors to 256 color (6x6x6 color cube) if false.
truecolor = true

#* Set to true to force tty mode regardless if a real tty has been detected or not.
#* Will force 16-color mode and TTY theme, set all graph symbols to "tty" and swap out other non tty friendly symbols.
force_tty = false

#* Option to disable presets. Either the default preset, custom presets, or all presets.
#* "Off" All presets are enabled.
#* "Default" preset is disabled.#* "Custom" presets are disabled.#* "All" presets are disabled.
disable_presets = "Off"

#* Define presets for the layout of the boxes. Preset 0 is always all boxes shown with default settings. Max 9 presets.
#* Format: "box_name:P:G,box_name:P:G" P=(0 or 1) for alternate positions, G=graph symbol to use for box.
#* Use whitespace " " as separator between different presets.
#* Example: "cpu:0:default,mem:0:tty,proc:1:default cpu:0:braille,proc:0:tty"
presets = "cpu:1:default,proc:0:default cpu:0:default,mem:0:default,net:0:default cpu:0:block,net:0:tty"

#* Set to True to enable "h,j,k,l,g,G" keys for directional control in lists.
#* Conflicting keys for h:"help" and k:"kill" is accessible while holding shift.
vim_keys = false

#* Disable all mouse events.
disable_mouse = false

#* Rounded corners on boxes, is ignored if TTY mode is ON.
rounded_corners = true

#* Use terminal synchronized output sequences to reduce flickering on supported terminals.
terminal_sync = true

#* Default symbols to use for graph creation, "braille", "block" or "tty".
#* "braille" offers the highest resolution but might not be included in all fonts.
#* "block" has half the resolution of braille but uses more common characters.
#* "tty" uses only 3 different symbols but will work with most fonts and should work in a real TTY.
#* Note that "tty" only has half the horizontal resolution of the other two, so will show a shorter historical view.
graph_symbol = "braille"

# Graph symbol to use for graphs in cpu box, "default", "braille", "block" or "tty".
graph_symbol_cpu = "default"

# Graph symbol to use for graphs in gpu box, "default", "braille", "block" or "tty".
graph_symbol_gpu = "default"

# Graph symbol to use for graphs in cpu box, "default", "braille", "block" or "tty".
graph_symbol_mem = "default"

# Graph symbol to use for graphs in cpu box, "default", "braille", "block" or "tty".
graph_symbol_net = "default"

# Graph symbol to use for graphs in cpu box, "default", "braille", "block" or "tty".
graph_symbol_proc = "default"

#* Manually set which boxes to show. Available values are "cpu mem net proc" and "gpu0" through "gpu5", separate values with whitespace.
shown_boxes = "cpu mem net proc"

#* Update time in milliseconds, recommended 2000 ms or above for better sample times for graphs.
update_ms = 2000

#* Processes sorting, "pid" "program" "arguments" "threads" "user" "memory" "cpu lazy" "cpu direct",
#* "cpu lazy" sorts top process over time (easier to follow), "cpu direct" updates top process directly.
proc_sorting = "cpu lazy"

#* Reverse sorting order, True or False.
proc_reversed = false

#* Show processes as a tree.
proc_tree = false

#* Use the cpu graph colors in the process list.
proc_colors = true

#* Use a darkening gradient in the process list.
proc_gradient = true

#* If process cpu usage should be of the core it's running on or usage of the total available cpu power.
proc_per_core = false

#* Show process memory as bytes instead of percent.
proc_mem_bytes = true

#* Show cpu graph for each process.
proc_cpu_graphs = true

#* Use /proc/[pid]/smaps for memory information in the process info box (very slow but more accurate)
proc_info_smaps = false

#* Show proc box on left side of screen instead of right.
proc_left = false

#* (Linux) Filter processes tied to the Linux kernel(similar behavior to htop).
proc_filter_kernel = false

#* Should the process list follow the selected process when detailed view is open.
proc_follow_detailed = true

#* In tree-view, always accumulate child process resources in the parent process.
proc_aggregate = false

#* In tree-view, auto-collapse processes with this many or more direct children when
#* entering tree mode. 0 to disable. Useful for collapsing multi-process apps like browsers.
proc_tree_auto_collapse = 0

#* Should cpu and memory usage display be preserved for dead processes when paused.
keep_dead_proc_usage = false

#* Sets the CPU stat shown in upper half of the CPU graph, "total" is always available.
#* Select from a list of detected attributes from the options menu.
cpu_graph_upper = "Auto"

#* Sets the CPU stat shown in lower half of the CPU graph, "total" is always available.
#* Select from a list of detected attributes from the options menu.
cpu_graph_lower = "Auto"

#* If gpu info should be shown in the cpu box. Available values = "Auto", "On" and "Off".
show_gpu_info = "Auto"

#* Toggles if the lower CPU graph should be inverted.
cpu_invert_lower = true

#* Set to True to completely disable the lower CPU graph.
cpu_single_graph = false

#* Show cpu box at bottom of screen instead of top.
cpu_bottom = false

#* Shows the system uptime in the CPU box.
show_uptime = true

#* Shows the CPU package current power consumption in watts. Requires running `make setcap` or `make setuid` or running with sudo.
show_cpu_watts = true

#* Show cpu temperature.
check_temp = true

#* Which sensor to use for cpu temperature, use options menu to select from list of available sensors.
cpu_sensor = "Auto"

#* Show temperatures for cpu cores also if check_temp is True and sensors has been found.
show_coretemp = true

#* Set a custom mapping between core and coretemp, can be needed on certain cpus to get correct temperature for correct core.
#* Use lm-sensors or similar to see which cores are reporting temperatures on your machine.
#* Format "x:y" x=core with wrong temp, y=core with correct temp, use space as separator between multiple entries.
#* Example: "4:0 5:1 6:3"
cpu_core_map = ""

#* Which temperature scale to use, available values: "celsius", "fahrenheit", "kelvin" and "rankine".
temp_scale = "celsius"

#* Use base 10 for bits/bytes sizes, KB = 1000 instead of KiB = 1024.
base_10_sizes = false

#* Show CPU frequency.
show_cpu_freq = true

#* How to calculate CPU frequency, available values: "first", "range", "lowest", "highest" and "average".
freq_mode = "first"

#* Draw a clock at top of screen, formatting according to strftime, empty string to disable.
#* Special formatting: /host = hostname | /user = username | /uptime = system uptime
clock_format = "%X"

#* Update main ui in background when menus are showing, set this to false if the menus is flickering too much for comfort.
background_update = true

#* Custom cpu model name, empty string to disable.
custom_cpu_name = ""

#* Optional filter for shown disks, should be full path of a mountpoint, separate multiple values with whitespace " ".
#* Only disks matching the filter will be shown. Prepend exclude= to only show disks not matching the filter. Examples: disks_filter="/boot /home/user", disks_filter="exclude=/boot /home/user"
disks_filter = ""

#* Show graphs instead of meters for memory values.
mem_graphs = true

#* Show mem box below net box instead of above.
mem_below_net = false

#* Count ZFS ARC in cached and available memory.
zfs_arc_cached = true

#* If swap memory should be shown in memory box.
show_swap = true

#* Show swap as a disk, ignores show_swap value above, inserts itself after first disk.
swap_disk = true

#* If mem box should be split to also show disks info.
show_disks = true

#* Filter out non physical disks. Set this to False to include network disks, RAM disks and similar.
only_physical = true

#* Read disks list from /etc/fstab. This also disables only_physical.
use_fstab = true

#* Setting this to True will hide all datasets, and only show ZFS pools. (IO stats will be calculated per-pool)
zfs_hide_datasets = false

#* Set to true to show available disk space for privileged users.
disk_free_priv = false

#* Toggles if io activity % (disk busy time) should be shown in regular disk usage view.
show_io_stat = true

#* Toggles io mode for disks, showing big graphs for disk read/write speeds.
io_mode = false

#* Set to True to show combined read/write io graphs in io mode.
io_graph_combined = false

#* Set the top speed for the io graphs in MiB/s (100 by default), use format "mountpoint:speed" separate disks with whitespace " ".
#* Example: "/mnt/media:100 /:20 /boot:1".
io_graph_speeds = ""

#* Swap the positions of the upload and download speed graphs. When true, upload will be on top.
swap_upload_download = false

#* Set fixed values for network graphs in Mebibits. Is only used if net_auto is also set to False.
net_download = 100

net_upload = 100

#* Use network graphs auto rescaling mode, ignores any values set above and rescales down to 10 Kibibytes at the lowest.
net_auto = true

#* Sync the auto scaling for download and upload to whichever currently has the highest scale.
net_sync = true

#* Starts with the Network Interface specified here.
net_iface = ""

#* "True" shows bitrates in base 10 (Kbps, Mbps). "False" shows bitrates in binary sizes (Kibps, Mibps, etc.). "Auto" uses base_10_sizes.
base_10_bitrate = "Auto"

#* Show battery stats in top right if battery is present.
show_battery = true

#* Which battery to use if multiple are present. "Auto" for auto detection.
selected_battery = "Auto"

#* Show power stats of battery next to charge indicator.
show_battery_watts = true

#* Set loglevel for "~/.local/state/btop.log" levels are: "ERROR" "WARNING" "INFO" "DEBUG".
#* The level set includes all lower levels, i.e. "DEBUG" will show all logging info.
log_level = "WARNING"

#* Automatically save current settings to config file on exit.
save_config_on_exit = true

#* Measure PCIe throughput on NVIDIA cards, may impact performance on certain cards.
nvml_measure_pcie_speeds = true

#* Measure PCIe throughput on AMD cards, may impact performance on certain cards.
rsmi_measure_pcie_speeds = true

#* Horizontally mirror the GPU graph.
gpu_mirror_graph = true

#* Set which GPU vendors to show. Available values are "nvidia amd intel apple"
shown_gpus = "nvidia amd intel apple"

#* Custom gpu0 model name, empty string to disable.
custom_gpu_name0 = ""

#* Custom gpu1 model name, empty string to disable.
custom_gpu_name1 = ""

#* Custom gpu2 model name, empty string to disable.
custom_gpu_name2 = ""

#* Custom gpu3 model name, empty string to disable.
custom_gpu_name3 = ""

#* Custom gpu4 model name, empty string to disable.
custom_gpu_name4 = ""

#* Custom gpu5 model name, empty string to disable.
custom_gpu_name5 = ""

````

## `~/.config/fastfetch/bunny.txt`

````text
 
  (\(\
 j". ..
 (  . .)
 |   ° ¡
 ¿     ;
 c?".UJ

````

## `~/.config/fastfetch/config.jsonc`

````jsonc
// fastfetch config, matched to the bunny screenshot.
// Run `fastfetch` (or `neofetch`, which is an alias for it).
{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {
    "type": "file-raw",
    "source": "~/.config/fastfetch/bunny.txt",
    "color": { "1": "white" },
    "padding": { "top": 0, "left": 2, "right": 5 }
  },
  "display": {
    "separator": "",
    "color": { "keys": "white", "title": "white", "output": "default" },
    "key": { "width": 10 }
  },
  "modules": [
    { "type": "title", "format": "{user-name}@{host-name}" },
    { "type": "os", "key": "os", "format": "{pretty-name}" },
    { "type": "host", "key": "host", "format": "{family}" },
    { "type": "kernel", "key": "kernel", "format": "{release}" },
    {
      "type": "command", "key": "cpu",
      "text": "grep -m1 'model name' /proc/cpuinfo | sed -E 's/.*: //; s/\\((R|TM)\\)//g; s/[0-9]+th Gen //; s/ CPU.*//; s/ @.*//; s/ +/ /g'"
    },
    { "type": "gpu", "key": "gpu", "format": "{name}" },
    { "type": "shell", "key": "shell", "format": "{exe-name}" },
    { "type": "terminal", "key": "terminal", "format": "{process-name}" },
    {
      "type": "command", "key": "session",
      "text": "s=${XDG_SESSION_TYPE:-tty}; case $s in x11) s=X11;; wayland) s=Wayland;; esac; echo \"${XDG_CURRENT_DESKTOP:-none} ($s)\""
    },
    {
      "type": "command", "key": "disk",
      "text": "df -B1 / | awk 'NR==2 {printf \"%.1f / %.1f GiB\", $3/2^30, $2/2^30}'"
    },
    {
      "type": "command", "key": "uptime",
      "text": "awk '{s=int($1); d=int(s/86400); h=int(s%86400/3600); m=int(s%3600/60); o=\"\"; if(d) o=d\"d \"; if(h) o=o h\"h \"; print o m\"m\"}' /proc/uptime"
    }
  ]
}

````

## `~/.config/fastfetch/rice.jsonc`

````jsonc
// OpenIndiana-style fetch: logo on top, four plain "Key: value" lines.
// Run: fastfetch -c rice   (your normal config.jsonc is untouched)
{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {
    "type": "file-raw",
    "source": "~/.config/fastfetch/bunny.txt",
    "position": "top",
    "padding": { "top": 0, "left": 8 }
  },
  "display": {
    "separator": ": ",
    "color": { "keys": "default", "title": "default", "output": "default" }
  },
  "modules": [
    { "type": "os", "key": "OS", "format": "{pretty-name} {arch}" },
    { "type": "kernel", "key": "Kernel", "format": "{sysname} {release}" },
    { "type": "shell", "key": "Shell", "format": "{exe-name} {version}" },
    { "type": "wm", "key": "Window Manager", "format": "{pretty-name} ({protocol-name})" }
  ]
}

````

## `~/.config/fish/conf.d/hypr-rice.fish`

````fish
# Hyprland-only tweaks from the hypr-rice setup. Does nothing in KDE or other sessions.
if set -q HYPRLAND_INSTANCE_SIGNATURE; and status is-interactive
    set -g fish_greeting
    # "(user /current/dir) " like the OpenIndiana prompt in the photo
    function fish_prompt
        printf '(%s %s) ' $USER $PWD
    end
    function fish_right_prompt
    end
    function fish_mode_prompt
    end
end

````

## `~/.config/fish/config.fish`

````fish
# ~/.config/fish/config.fish
# Previous version: config.fish.bak-2026-12-12
#
# This used to just source /usr/share/cachyos-fish-config/cachyos-config.fish.
# The useful parts of that file are copied below, minus the broken or noisy ones.

# --- PATH (needed by scripts too, so it comes before the interactive check) ---
fish_add_path -g ~/.local/bin ~/.cargo/bin
test -f ~/.fish_profile; and source ~/.fish_profile

status is-interactive; or exit

# --- Notifications when a long command finishes (CachyOS "done" plugin) -----
test -f /usr/share/cachyos-fish-config/conf.d/done.fish; and source /usr/share/cachyos-fish-config/conf.d/done.fish
set -g __done_min_cmd_duration 10000
set -g __done_notification_urgency_level low

# --- Greeting ----------------------------------------------------------------
# No fastfetch on every new shell. Run `fastfetch` yourself when you want it.
set -g fish_greeting

# --- Colors --------------------------------------------------------------------
# Syntax highlighting colors. Preview others with `fish_config theme demo`,
# list them with `fish_config theme list`.
fish_config theme choose catppuccin-mocha --color-theme=dark

# --- Prompt (pure) -------------------------------------------------------------
# Two lines: directory, git branch and timing on top, ❯ underneath.
set -g pure_color_primary         blue
set -g pure_color_info            cyan
set -g pure_color_mute            brblack
set -g pure_color_success         green
set -g pure_color_danger          red
set -g pure_color_warning         yellow
set -g pure_color_git_branch      magenta
set -g pure_color_git_dirty       yellow
set -g pure_shorten_prompt_current_directory_length 1   # ~/.c/fish instead of /home/ace/.config/fish
set -g pure_truncate_prompt_current_directory_keeps 3
set -g pure_threshold_command_duration 3
set -g pure_show_jobs true
set -g pure_show_exit_status true

# Same as pure's own version, but without the leading ~ (~/Quill shows as Quill,
# and your home folder itself shows as "home").
function _pure_parse_directory --argument-names max_path_length
    set -l folder (fish_prompt_pwd_dir_length=$pure_shorten_prompt_current_directory_length prompt_pwd)
    if test -n "$max_path_length"; and test (string length -- $folder) -gt $max_path_length
        set folder (fish_prompt_pwd_dir_length=1 prompt_pwd)
    end
    if test "$pure_truncate_prompt_current_directory_keeps" -ge 1
        set folder (string split / -- $folder | tail -n $pure_truncate_prompt_current_directory_keeps | string join /)
    end
    set folder (string replace -r '^~/' '' -- $folder)
    test "$folder" = '~'; and set folder home
    echo $folder
end

# --- Man pages through bat ---------------------------------------------------------
set -gx MANROFFOPT -c
set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"

# --- !! and !$ ---------------------------------------------------------------------
# Typing !! inserts the last command (so `sudo !!` works), !$ its last argument.
function __history_previous_command
    switch (commandline -t)
        case '!'
            commandline -t $history[1]
            commandline -f repaint
        case '*'
            commandline -i !
    end
end

function __history_previous_command_arguments
    switch (commandline -t)
        case '!'
            commandline -t ''
            commandline -f history-token-search-backward
        case '*'
            commandline -i '$'
    end
end

bind ! __history_previous_command
bind '$' __history_previous_command_arguments

# --- Listing -------------------------------------------------------------------------
# Plain `ls` no longer shows hidden files and a long listing every time.
alias ls 'eza --group-directories-first --icons=auto'
alias la 'eza -a --group-directories-first --icons=auto'
alias ll 'eza -l --git --group-directories-first --icons=auto'
alias lla 'eza -al --git --group-directories-first --icons=auto'
alias lt 'eza -T --level=2 --group-directories-first --icons=auto'

# --- Abbreviations (expand as you type, so history shows the real command) ----------
abbr -a .. 'cd ..'
abbr -a ... 'cd ../..'
abbr -a .... 'cd ../../..'
abbr -a gs 'git status -sb'
abbr -a gd 'git diff'
abbr -a gl 'git log --oneline --graph -20'

# Pacman / CachyOS
abbr -a update 'sudo cachyos-rate-mirrors && sudo pacman -Syu'
abbr -a mirror 'sudo cachyos-rate-mirrors'
abbr -a cleanup 'sudo pacman -Rns (pacman -Qtdq)'
abbr -a fixpacman 'sudo rm /var/lib/pacman/db.lck'
abbr -a grubup 'sudo grub-mkconfig -o /boot/grub/grub.cfg'
abbr -a jctl 'journalctl -p 3 -xb'
alias big "expac -H M '%m\t%n' | sort -h | nl"
alias rip "expac --timefmt='%Y-%m-%d %T' '%l\t%n %v' | sort | tail -200 | nl"

alias grep 'grep --color=auto'
alias wget 'wget -c'

function history
    builtin history --show-time='%F %T ' $argv
end

alias neofetch fastfetch

````

## `~/.config/foot/foot.ini`

````ini
# st look-alike: gray background, light text, Courier-style mono
[main]
font=Nimbus Mono PS:style=Bold:size=11
pad=6x6
term=xterm-256color
title=st

[cursor]
style=block
blink=no

[colors-dark]
alpha=1.0
background=3a3a3a
foreground=e6e6e6
regular0=222222
regular1=cc6666
regular2=99b27f
regular3=d8c48a
regular4=8fa6c0
regular5=b294bb
regular6=8abeb7
regular7=d0d0d0
bright0=666666
bright1=d58d8d
bright2=b5c79f
bright3=e5d6a7
bright4=adbdd2
bright5=c7b2cd
bright6=a9d0cb
bright7=ffffff
selection-foreground=3a3a3a
selection-background=e6e6e6

````

## `~/.config/fuzzel/fuzzel.ini`

````ini
# App launcher: a compact dmenu-style list centred on screen, in the
# bar's font and colours. No icons.
[main]
font=Nimbus Mono PS:style=Bold:pixelsize=15
dpi-aware=no
prompt="> "
icons-enabled=no
terminal=/home/ace/.local/bin/quill -e
anchor=center
width=34
lines=12
horizontal-pad=10
vertical-pad=6
inner-pad=2
line-height=21
match-mode=fzf
show-actions=no

[colors]
background=222222ff
text=eeeeeeff
prompt=eeeeeeff
input=eeeeeeff
match=ffffffff
selection=bbbbbbff
selection-text=222222ff
selection-match=000000ff
counter=777777ff
border=bbbbbbff

[border]
width=1
radius=0

````

## `~/.config/gtk-3.0/colors.css`

````css
@define-color borders_breeze #4c4e51;
@define-color content_view_bg_breeze #141618;
@define-color error_color_backdrop_breeze #da4453;
@define-color error_color_breeze #da4453;
@define-color error_color_insensitive_backdrop_breeze #55242b;
@define-color error_color_insensitive_breeze #55242b;
@define-color insensitive_base_color_breeze #131517;
@define-color insensitive_base_fg_color_breeze #606263;
@define-color insensitive_bg_color_breeze #1f2124;
@define-color insensitive_borders_breeze #2d3033;
@define-color insensitive_fg_color_breeze #686a6c;
@define-color insensitive_selected_bg_color_breeze #1f2124;
@define-color insensitive_selected_fg_color_breeze #686a6c;
@define-color insensitive_unfocused_bg_color_breeze #1f2124;
@define-color insensitive_unfocused_fg_color_breeze #686a6c;
@define-color insensitive_unfocused_selected_bg_color_breeze #1f2124;
@define-color insensitive_unfocused_selected_fg_color_breeze #686a6c;
@define-color link_color_breeze #1d99f3;
@define-color link_visited_color_breeze #9b59b6;
@define-color success_color_backdrop_breeze #27ae60;
@define-color success_color_breeze #27ae60;
@define-color success_color_insensitive_backdrop_breeze #19482f;
@define-color success_color_insensitive_breeze #19482f;
@define-color theme_base_color_breeze #141618;
@define-color theme_bg_color_breeze #202326;
@define-color theme_button_background_backdrop_breeze #292c30;
@define-color theme_button_background_backdrop_insensitive_breeze #272a2e;
@define-color theme_button_background_insensitive_breeze #272a2e;
@define-color theme_button_background_normal_breeze #292c30;
@define-color theme_button_decoration_focus_backdrop_breeze #3daee9;
@define-color theme_button_decoration_focus_backdrop_insensitive_breeze #2e556b;
@define-color theme_button_decoration_focus_breeze #3daee9;
@define-color theme_button_decoration_focus_insensitive_breeze #2e556b;
@define-color theme_button_decoration_hover_backdrop_breeze #3daee9;
@define-color theme_button_decoration_hover_backdrop_insensitive_breeze #2e556b;
@define-color theme_button_decoration_hover_breeze #3daee9;
@define-color theme_button_decoration_hover_insensitive_breeze #2e556b;
@define-color theme_button_foreground_active_backdrop_breeze #fcfcfc;
@define-color theme_button_foreground_active_backdrop_insensitive_breeze #686a6c;
@define-color theme_button_foreground_active_breeze #fcfcfc;
@define-color theme_button_foreground_active_insensitive_breeze #686a6c;
@define-color theme_button_foreground_backdrop_breeze #fcfcfc;
@define-color theme_button_foreground_backdrop_insensitive_breeze #6d6f72;
@define-color theme_button_foreground_insensitive_breeze #6d6f72;
@define-color theme_button_foreground_normal_breeze #fcfcfc;
@define-color theme_fg_color_breeze #fcfcfc;
@define-color theme_header_background_backdrop_breeze #202326;
@define-color theme_header_background_breeze #292c30;
@define-color theme_header_background_light_breeze #202326;
@define-color theme_header_foreground_backdrop_breeze #fcfcfc;
@define-color theme_header_foreground_breeze #fcfcfc;
@define-color theme_header_foreground_insensitive_backdrop_breeze #fcfcfc;
@define-color theme_header_foreground_insensitive_breeze #fcfcfc;
@define-color theme_hovering_selected_bg_color_breeze #3daee9;
@define-color theme_selected_bg_color_breeze #3daee9;
@define-color theme_selected_fg_color_breeze #fcfcfc;
@define-color theme_text_color_breeze #fcfcfc;
@define-color theme_titlebar_background_backdrop_breeze #202326;
@define-color theme_titlebar_background_breeze #292c30;
@define-color theme_titlebar_background_light_breeze #202326;
@define-color theme_titlebar_foreground_backdrop_breeze #fcfcfc;
@define-color theme_titlebar_foreground_breeze #fcfcfc;
@define-color theme_titlebar_foreground_insensitive_backdrop_breeze #fcfcfc;
@define-color theme_titlebar_foreground_insensitive_breeze #fcfcfc;
@define-color theme_unfocused_base_color_breeze #141618;
@define-color theme_unfocused_bg_color_breeze #202326;
@define-color theme_unfocused_fg_color_breeze #fcfcfc;
@define-color theme_unfocused_selected_bg_color_alt_breeze #1b4155;
@define-color theme_unfocused_selected_bg_color_breeze #1b4155;
@define-color theme_unfocused_selected_fg_color_breeze #fcfcfc;
@define-color theme_unfocused_text_color_breeze #fcfcfc;
@define-color theme_unfocused_view_bg_color_breeze #131517;
@define-color theme_unfocused_view_text_color_breeze #606263;
@define-color theme_view_active_decoration_color_breeze #3daee9;
@define-color theme_view_hover_decoration_color_breeze #3daee9;
@define-color tooltip_background_breeze #292c30;
@define-color tooltip_border_breeze #535659;
@define-color tooltip_text_breeze #fcfcfc;
@define-color unfocused_borders_breeze #4c4e51;
@define-color unfocused_insensitive_borders_breeze #2d3033;
@define-color warning_color_backdrop_breeze #f67400;
@define-color warning_color_breeze #f67400;
@define-color warning_color_insensitive_backdrop_breeze #5e340f;
@define-color warning_color_insensitive_breeze #5e340f;

````

## `~/.config/gtk-3.0/gtk.css`

````css
@import 'colors.css';
````

## `~/.config/gtk-3.0/settings.ini`

````ini
[Settings]
gtk-application-prefer-dark-theme=true
gtk-button-images=true
gtk-cursor-blink=true
gtk-cursor-blink-time=1000
gtk-cursor-theme-name=capitaine-cursors
gtk-cursor-theme-size=24
gtk-decoration-layout=icon:minimize,maximize,close
gtk-enable-animations=true
gtk-font-name=Noto Sans,  10
gtk-icon-theme-name=breeze-dark
gtk-menu-images=true
gtk-modules=colorreload-gtk-module:window-decorations-gtk-module
gtk-primary-button-warps-slider=true
gtk-sound-theme-name=ocean
gtk-theme-name=Breeze
gtk-toolbar-style=3
gtk-xft-dpi=98304

````

## `~/.config/gtk-3.0/window_decorations.css`

````css
headerbar button.titlebutton.close, .titlebar button.titlebutton.close {
  background-image: url("assets/close-normal.svg"); }

headerbar button.titlebutton.close:hover, .titlebar button.titlebutton.close:hover {
  background-image: url("assets/close-hover.svg"); }

headerbar button.titlebutton.close:active, .titlebar button.titlebutton.close:active {
  background-image: url("assets/close-active.svg"); }

headerbar button.titlebutton.close:backdrop, .titlebar button.titlebutton.close:backdrop {
  background-image: url("assets/close-backdrop-normal.svg"); }

headerbar button.titlebutton.close:backdrop:hover, .titlebar button.titlebutton.close:backdrop:hover {
  background-image: url("assets/close-backdrop-hover.svg"); }

headerbar button.titlebutton.close:backdrop:active, .titlebar button.titlebutton.close:backdrop:active {
  background-image: url("assets/close-backdrop-active.svg"); }

headerbar button.titlebutton.maximize, .titlebar button.titlebutton.maximize {
  background-image: url("assets/maximize-normal.svg"); }

headerbar button.titlebutton.maximize:hover, .titlebar button.titlebutton.maximize:hover {
  background-image: url("assets/maximize-hover.svg"); }

headerbar button.titlebutton.maximize:active, .titlebar button.titlebutton.maximize:active {
  background-image: url("assets/maximize-active.svg"); }

headerbar button.titlebutton.maximize:backdrop, .titlebar button.titlebutton.maximize:backdrop {
  background-image: url("assets/maximize-backdrop-normal.svg"); }

headerbar button.titlebutton.maximize:backdrop:hover, .titlebar button.titlebutton.maximize:backdrop:hover {
  background-image: url("assets/maximize-backdrop-hover.svg"); }

headerbar button.titlebutton.maximize:backdrop:active, .titlebar button.titlebutton.maximize:backdrop:active {
  background-image: url("assets/maximize-backdrop-active.svg"); }

headerbar button.titlebutton.minimize, .titlebar button.titlebutton.minimize {
  background-image: url("assets/minimize-normal.svg"); }

headerbar button.titlebutton.minimize:hover, .titlebar button.titlebutton.minimize:hover {
  background-image: url("assets/minimize-hover.svg"); }

headerbar button.titlebutton.minimize:active, .titlebar button.titlebutton.minimize:active {
  background-image: url("assets/minimize-active.svg"); }

headerbar button.titlebutton.minimize:backdrop, .titlebar button.titlebutton.minimize:backdrop {
  background-image: url("assets/minimize-backdrop-normal.svg"); }

headerbar button.titlebutton.minimize:backdrop:hover, .titlebar button.titlebutton.minimize:backdrop:hover {
  background-image: url("assets/minimize-backdrop-hover.svg"); }

headerbar button.titlebutton.minimize:backdrop:active, .titlebar button.titlebutton.minimize:backdrop:active {
  background-image: url("assets/minimize-backdrop-active.svg"); }

.maximized headerbar button.titlebutton.maximize, .maximized .titlebar button.titlebutton.maximize {
  background-image: url("assets/maximized-normal.svg"); }

.maximized headerbar button.titlebutton.maximize:hover, .maximized .titlebar button.titlebutton.maximize:hover {
  background-image: url("assets/maximized-hover.svg"); }

.maximized headerbar button.titlebutton.maximize:active, .maximized .titlebar button.titlebutton.maximize:active {
  background-image: url("assets/maximized-active.svg"); }

.maximized headerbar button.titlebutton.maximize:backdrop, .maximized .titlebar button.titlebutton.maximize:backdrop {
  background-image: url("assets/maximized-backdrop-normal.svg"); }

.maximized headerbar button.titlebutton.maximize:backdrop:hover, .maximized .titlebar button.titlebutton.maximize:backdrop:hover {
  background-image: url("assets/maximized-backdrop-hover.svg"); }

.maximized headerbar button.titlebutton.maximize:backdrop:active, .maximized .titlebar button.titlebutton.maximize:backdrop:active {
  background-image: url("assets/maximized-backdrop-active.svg"); }

````

## `~/.config/gtk-4.0/colors.css`

````css
@define-color borders_breeze #4c4e51;
@define-color content_view_bg_breeze #141618;
@define-color error_color_backdrop_breeze #da4453;
@define-color error_color_breeze #da4453;
@define-color error_color_insensitive_backdrop_breeze #55242b;
@define-color error_color_insensitive_breeze #55242b;
@define-color insensitive_base_color_breeze #131517;
@define-color insensitive_base_fg_color_breeze #606263;
@define-color insensitive_bg_color_breeze #1f2124;
@define-color insensitive_borders_breeze #2d3033;
@define-color insensitive_fg_color_breeze #686a6c;
@define-color insensitive_selected_bg_color_breeze #1f2124;
@define-color insensitive_selected_fg_color_breeze #686a6c;
@define-color insensitive_unfocused_bg_color_breeze #1f2124;
@define-color insensitive_unfocused_fg_color_breeze #686a6c;
@define-color insensitive_unfocused_selected_bg_color_breeze #1f2124;
@define-color insensitive_unfocused_selected_fg_color_breeze #686a6c;
@define-color link_color_breeze #1d99f3;
@define-color link_visited_color_breeze #9b59b6;
@define-color success_color_backdrop_breeze #27ae60;
@define-color success_color_breeze #27ae60;
@define-color success_color_insensitive_backdrop_breeze #19482f;
@define-color success_color_insensitive_breeze #19482f;
@define-color theme_base_color_breeze #141618;
@define-color theme_bg_color_breeze #202326;
@define-color theme_button_background_backdrop_breeze #292c30;
@define-color theme_button_background_backdrop_insensitive_breeze #272a2e;
@define-color theme_button_background_insensitive_breeze #272a2e;
@define-color theme_button_background_normal_breeze #292c30;
@define-color theme_button_decoration_focus_backdrop_breeze #3daee9;
@define-color theme_button_decoration_focus_backdrop_insensitive_breeze #2e556b;
@define-color theme_button_decoration_focus_breeze #3daee9;
@define-color theme_button_decoration_focus_insensitive_breeze #2e556b;
@define-color theme_button_decoration_hover_backdrop_breeze #3daee9;
@define-color theme_button_decoration_hover_backdrop_insensitive_breeze #2e556b;
@define-color theme_button_decoration_hover_breeze #3daee9;
@define-color theme_button_decoration_hover_insensitive_breeze #2e556b;
@define-color theme_button_foreground_active_backdrop_breeze #fcfcfc;
@define-color theme_button_foreground_active_backdrop_insensitive_breeze #686a6c;
@define-color theme_button_foreground_active_breeze #fcfcfc;
@define-color theme_button_foreground_active_insensitive_breeze #686a6c;
@define-color theme_button_foreground_backdrop_breeze #fcfcfc;
@define-color theme_button_foreground_backdrop_insensitive_breeze #6d6f72;
@define-color theme_button_foreground_insensitive_breeze #6d6f72;
@define-color theme_button_foreground_normal_breeze #fcfcfc;
@define-color theme_fg_color_breeze #fcfcfc;
@define-color theme_header_background_backdrop_breeze #202326;
@define-color theme_header_background_breeze #292c30;
@define-color theme_header_background_light_breeze #202326;
@define-color theme_header_foreground_backdrop_breeze #fcfcfc;
@define-color theme_header_foreground_breeze #fcfcfc;
@define-color theme_header_foreground_insensitive_backdrop_breeze #fcfcfc;
@define-color theme_header_foreground_insensitive_breeze #fcfcfc;
@define-color theme_hovering_selected_bg_color_breeze #3daee9;
@define-color theme_selected_bg_color_breeze #3daee9;
@define-color theme_selected_fg_color_breeze #fcfcfc;
@define-color theme_text_color_breeze #fcfcfc;
@define-color theme_titlebar_background_backdrop_breeze #202326;
@define-color theme_titlebar_background_breeze #292c30;
@define-color theme_titlebar_background_light_breeze #202326;
@define-color theme_titlebar_foreground_backdrop_breeze #fcfcfc;
@define-color theme_titlebar_foreground_breeze #fcfcfc;
@define-color theme_titlebar_foreground_insensitive_backdrop_breeze #fcfcfc;
@define-color theme_titlebar_foreground_insensitive_breeze #fcfcfc;
@define-color theme_unfocused_base_color_breeze #141618;
@define-color theme_unfocused_bg_color_breeze #202326;
@define-color theme_unfocused_fg_color_breeze #fcfcfc;
@define-color theme_unfocused_selected_bg_color_alt_breeze #1b4155;
@define-color theme_unfocused_selected_bg_color_breeze #1b4155;
@define-color theme_unfocused_selected_fg_color_breeze #fcfcfc;
@define-color theme_unfocused_text_color_breeze #fcfcfc;
@define-color theme_unfocused_view_bg_color_breeze #131517;
@define-color theme_unfocused_view_text_color_breeze #606263;
@define-color theme_view_active_decoration_color_breeze #3daee9;
@define-color theme_view_hover_decoration_color_breeze #3daee9;
@define-color tooltip_background_breeze #292c30;
@define-color tooltip_border_breeze #535659;
@define-color tooltip_text_breeze #fcfcfc;
@define-color unfocused_borders_breeze #4c4e51;
@define-color unfocused_insensitive_borders_breeze #2d3033;
@define-color warning_color_backdrop_breeze #f67400;
@define-color warning_color_breeze #f67400;
@define-color warning_color_insensitive_backdrop_breeze #5e340f;
@define-color warning_color_insensitive_breeze #5e340f;

````

## `~/.config/gtk-4.0/gtk.css`

````css
@import 'colors.css';
````

## `~/.config/gtk-4.0/settings.ini`

````ini
[Settings]
gtk-application-prefer-dark-theme=true
gtk-cursor-blink=true
gtk-cursor-blink-time=1000
gtk-cursor-theme-name=capitaine-cursors
gtk-cursor-theme-size=24
gtk-decoration-layout=icon:minimize,maximize,close
gtk-enable-animations=true
gtk-font-name=Noto Sans,  10
gtk-icon-theme-name=breeze-dark
gtk-primary-button-warps-slider=true
gtk-sound-theme-name=ocean
gtk-xft-dpi=98304

````

## `~/.config/gtk-4.0/window_decorations.css`

````css
headerbar button.titlebutton.close, .titlebar button.titlebutton.close {
  background-image: url("assets/close-normal.svg"); }

headerbar button.titlebutton.close:hover, .titlebar button.titlebutton.close:hover {
  background-image: url("assets/close-hover.svg"); }

headerbar button.titlebutton.close:active, .titlebar button.titlebutton.close:active {
  background-image: url("assets/close-active.svg"); }

headerbar button.titlebutton.close:backdrop, .titlebar button.titlebutton.close:backdrop {
  background-image: url("assets/close-backdrop-normal.svg"); }

headerbar button.titlebutton.close:backdrop:hover, .titlebar button.titlebutton.close:backdrop:hover {
  background-image: url("assets/close-backdrop-hover.svg"); }

headerbar button.titlebutton.close:backdrop:active, .titlebar button.titlebutton.close:backdrop:active {
  background-image: url("assets/close-backdrop-active.svg"); }

headerbar button.titlebutton.maximize, .titlebar button.titlebutton.maximize {
  background-image: url("assets/maximize-normal.svg"); }

headerbar button.titlebutton.maximize:hover, .titlebar button.titlebutton.maximize:hover {
  background-image: url("assets/maximize-hover.svg"); }

headerbar button.titlebutton.maximize:active, .titlebar button.titlebutton.maximize:active {
  background-image: url("assets/maximize-active.svg"); }

headerbar button.titlebutton.maximize:backdrop, .titlebar button.titlebutton.maximize:backdrop {
  background-image: url("assets/maximize-backdrop-normal.svg"); }

headerbar button.titlebutton.maximize:backdrop:hover, .titlebar button.titlebutton.maximize:backdrop:hover {
  background-image: url("assets/maximize-backdrop-hover.svg"); }

headerbar button.titlebutton.maximize:backdrop:active, .titlebar button.titlebutton.maximize:backdrop:active {
  background-image: url("assets/maximize-backdrop-active.svg"); }

headerbar button.titlebutton.minimize, .titlebar button.titlebutton.minimize {
  background-image: url("assets/minimize-normal.svg"); }

headerbar button.titlebutton.minimize:hover, .titlebar button.titlebutton.minimize:hover {
  background-image: url("assets/minimize-hover.svg"); }

headerbar button.titlebutton.minimize:active, .titlebar button.titlebutton.minimize:active {
  background-image: url("assets/minimize-active.svg"); }

headerbar button.titlebutton.minimize:backdrop, .titlebar button.titlebutton.minimize:backdrop {
  background-image: url("assets/minimize-backdrop-normal.svg"); }

headerbar button.titlebutton.minimize:backdrop:hover, .titlebar button.titlebutton.minimize:backdrop:hover {
  background-image: url("assets/minimize-backdrop-hover.svg"); }

headerbar button.titlebutton.minimize:backdrop:active, .titlebar button.titlebutton.minimize:backdrop:active {
  background-image: url("assets/minimize-backdrop-active.svg"); }

.maximized headerbar button.titlebutton.maximize, .maximized .titlebar button.titlebutton.maximize {
  background-image: url("assets/maximized-normal.svg"); }

.maximized headerbar button.titlebutton.maximize:hover, .maximized .titlebar button.titlebutton.maximize:hover {
  background-image: url("assets/maximized-hover.svg"); }

.maximized headerbar button.titlebutton.maximize:active, .maximized .titlebar button.titlebutton.maximize:active {
  background-image: url("assets/maximized-active.svg"); }

.maximized headerbar button.titlebutton.maximize:backdrop, .maximized .titlebar button.titlebutton.maximize:backdrop {
  background-image: url("assets/maximized-backdrop-normal.svg"); }

.maximized headerbar button.titlebutton.maximize:backdrop:hover, .maximized .titlebar button.titlebutton.maximize:backdrop:hover {
  background-image: url("assets/maximized-backdrop-hover.svg"); }

.maximized headerbar button.titlebutton.maximize:backdrop:active, .maximized .titlebar button.titlebutton.maximize:backdrop:active {
  background-image: url("assets/maximized-backdrop-active.svg"); }

````

## `~/.config/hypr/hyprland.lua`

````lua
-- dwm-on-OpenIndiana look for Hyprland 0.57 (Lua config).
-- Flat gray windows with thin light borders over a landscape, no animations,
-- no rounding, no blur, no shadows. dwm-style master layout and keybinds.

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- full path: ~/.local/bin is not always on PATH in a fresh graphical session
local terminal = os.getenv("HOME") .. "/.local/bin/quill"
local menu = 'wmenu-run -f "Nimbus Mono PS Bold 11" -N 222222 -n eeeeee -M 222222 -m eeeeee -S bbbbbb -s 222222'

---- autostart ----
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaybg -m fill -i " .. os.getenv("HOME") .. "/Pictures/Wallpapers/hills.jpg")
    hl.exec_cmd("mako")
    -- lock on lid close / suspend and on `loginctl lock-session` (Super+Shift+L)
    hl.exec_cmd([[swayidle -w before-sleep 'loginctl lock-session; sleep 1' lock 'pidof hyprlock || (hyprlock &)']])
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    -- Bluetooth tray icon (shows in Waybar's tray)
    hl.exec_cmd("blueman-applet")
    -- hl.exec_cmd(terminal .. ' -e fish -C "fastfetch -c rice"')
end)

-- put ~/.local/bin first so launchers find the claude-desktop wrapper there
-- (it starts Claude with GNOME Keyring so the sign-in survives a restart)
hl.env("PATH", os.getenv("HOME") .. "/.local/bin:" .. (os.getenv("PATH") or "/usr/bin"))
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- Qt/KDE apps (Dolphin etc.): use KDE's theme plugin so they follow your
-- Breeze Dark colours instead of the light Qt default.
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")  -- was "kde"; qt6ct avoids needing Plasma

---- look ----
hl.config({
    general = {
        layout = "master",
        gaps_in = 14,
        gaps_out = 34,
        border_size = 2,
        col = {
            active_border = "rgb(bbbbbb)",
            inactive_border = "rgb(444444)",
        },
        resize_on_border = true,
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = { enabled = false },
        blur = { enabled = false },
    },
    animations = { enabled = false },
    master = {
        new_status = "master",
        mfact = 0.55,
    },
    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        background_color = 0xff222222,
    },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        touchpad = {
            natural_scroll = false,
            tap_to_click = true,
        },
    },
})

-- Quill restores its last window size, which can make Hyprland float it.
-- Floating windows always sit above tiled ones, so keep Quill tiled.
hl.window_rule({
    name = "tile-quill",
    match = { class = "^quill$" },
    tile = true,
})

hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

---- keys: dwm defaults plus a few extras ----
local mod = "SUPER"
local function key(k) return mod .. " + " .. k end

hl.bind(key("SHIFT + Return"), hl.dsp.exec_cmd(terminal))
hl.bind(key("Return"), hl.dsp.exec_cmd(terminal))
hl.bind(key("P"), hl.dsp.exec_cmd("fuzzel"))          -- installed apps
hl.bind(key("SHIFT + P"), hl.dsp.exec_cmd(menu))      -- dmenu-style: any command by name
hl.bind(key("E"), hl.dsp.exec_cmd("dolphin"))          -- file manager
hl.bind(key("C"), hl.dsp.window.close())
hl.bind(key("SHIFT + C"), hl.dsp.window.close())  -- dwm's original
hl.bind(key("SHIFT + Q"), hl.dsp.exit())
hl.bind(key("SHIFT + L"), hl.dsp.exec_cmd("loginctl lock-session"))  -- lock screen

hl.bind(key("J"), hl.dsp.layout("cyclenext"))
hl.bind(key("K"), hl.dsp.layout("cycleprev"))
hl.bind(key("SHIFT + J"), hl.dsp.layout("swapnext"))
hl.bind(key("SHIFT + K"), hl.dsp.layout("swapprev"))
hl.bind(key("H"), hl.dsp.layout("mfact -0.05"))
hl.bind(key("L"), hl.dsp.layout("mfact +0.05"))
hl.bind(key("Z"), hl.dsp.layout("swapwithmaster master"))
hl.bind(key("I"), hl.dsp.layout("addmaster"))
hl.bind(key("D"), hl.dsp.layout("removemaster"))

hl.bind(key("SHIFT + Space"), hl.dsp.window.float({ action = "toggle" }))
hl.bind(key("F"), hl.dsp.window.fullscreen())
hl.bind(key("B"), hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))

for i = 1, 9 do
    hl.bind(key(tostring(i)), hl.dsp.focus({ workspace = i }))
    hl.bind(key("SHIFT + " .. i), hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind(key("Tab"), hl.dsp.focus({ workspace = "previous" }))

-- Alt+Tab / Alt+Shift+Tab: step through the windows on the current tag only
-- (left to right, top to bottom). Never switches to another tag.
local function pos(w)
    local a = w.at
    if type(a) ~= "table" then return 0, 0 end
    return a.x or a[1] or 0, a.y or a[2] or 0
end

local function cycle_windows(step)
    local here = hl.get_active_workspace()
    if not here or not here.id then return end
    local list = {}
    for _, w in ipairs(hl.get_windows({ mapped = true })) do
        local ws = w.workspace
        if ws and ws.id == here.id and not w.hidden then
            table.insert(list, w)
        end
    end
    if #list < 2 then return end
    table.sort(list, function(a, b)
        local ax, ay = pos(a)
        local bx, by = pos(b)
        if ax ~= bx then return ax < bx end
        return ay < by
    end)
    local cur = 0
    for i, w in ipairs(list) do
        if w.active then cur = i break end
    end
    local nxt = ((cur - 1 + step) % #list) + 1
    if cur == 0 then nxt = 1 end
    local addr = list[nxt].address
    if addr:sub(1, 2) ~= "0x" then addr = "0x" .. addr end
    hl.dispatch(hl.dsp.focus({ window = "address:" .. addr }))
end

hl.bind("ALT + Tab", function() cycle_windows(1) end)
hl.bind("ALT + SHIFT + Tab", function() cycle_windows(-1) end)

hl.bind(key("mouse:272"), hl.dsp.window.drag(), { mouse = true })
hl.bind(key("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- screenshots to ~/Pictures/Screenshots: whole screen / a region
local shot = '~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png'
hl.bind("Print", hl.dsp.exec_cmd("grim " .. shot))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('grim -g "$(slurp)" ' .. shot))

-- laptop keys
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), held)

````

## `~/.config/hypr/hyprlock.conf`

````ini
# hyprlock: blurred wallpaper, big clock, flat square input. Matches the
# dwm-style rice (gray #222222 / #bbbbbb / #eeeeee, Nimbus Mono PS, no rounding).

general {
    hide_cursor = true
    grace = 0
    ignore_empty_input = true
}

background {
    monitor =
    path = ~/Pictures/Wallpapers/hills.jpg
    blur_passes = 3
    blur_size = 6
    brightness = 0.55
    contrast = 0.9
    vibrancy = 0.1
}

# time
label {
    monitor =
    text = cmd[update:1000] date +"%-I:%M %p"
    color = rgb(eeeeee)
    font_size = 110
    font_family = Nimbus Mono PS Bold
    position = 0, 180
    halign = center
    valign = center
    shadow_passes = 2
    shadow_size = 4
}

# date
label {
    monitor =
    text = cmd[update:60000] date +"%A, %d %B"
    color = rgb(bbbbbb)
    font_size = 20
    font_family = Nimbus Mono PS
    position = 0, 75
    halign = center
    valign = center
    shadow_passes = 2
}

# password box
input-field {
    monitor =
    size = 320, 46
    outline_thickness = 2
    rounding = 0
    outer_color = rgb(bbbbbb)
    inner_color = rgba(222222ee)
    font_color = rgb(eeeeee)
    check_color = rgb(eeeeee)
    fail_color = rgb(cc4444)
    capslock_color = rgb(d0a040)
    fade_on_empty = false
    dots_size = 0.25
    dots_spacing = 0.3
    dots_center = true
    placeholder_text = <span foreground="##888888">password</span>
    fail_text = <span foreground="##cc4444">wrong ($ATTEMPTS)</span>
    font_family = Nimbus Mono PS
    position = 0, -40
    halign = center
    valign = center
}

# user
label {
    monitor =
    text = $USER@meow
    color = rgb(888888)
    font_size = 12
    font_family = Nimbus Mono PS
    position = 0, -95
    halign = center
    valign = center
}

````

## `~/.config/mako/config`

````text
font=Nimbus Mono PS Bold 11
background-color=#222222
text-color=#eeeeee
border-color=#bbbbbb
border-size=1
border-radius=0
padding=6
margin=26,10,0,0
default-timeout=5000

````

## `~/.config/micro/bindings.json`

````jsonc
{}
````

## `~/.config/micro/settings.json`

````jsonc
{
    "colorscheme": "catppuccin-macchiato"
}

````

## `~/.config/qt6ct/qt6ct.conf`

````ini
[Appearance]
color_scheme_path=/usr/share/qt6ct/colors/darker.conf
custom_palette=true
icon_theme=breeze-dark
standard_dialogs=default
style=Breeze

[Fonts]
fixed="Hack,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0"
general="Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0"

[Interface]
activate_item_on_single_click=1
buttonbox_layout=0
cursor_flash_time=1000
dialog_buttons_have_icons=1
double_click_interval=400
gui_effects=@Invalid()
keyboard_scheme=2
menus_have_icons=true
show_shortcuts_in_context_menus=true
stylesheets=@Invalid()
toolbutton_style=4
underline_shortcut=1
wheel_scroll_lines=3

[SettingsWindow]
geometry=@ByteArray(\x1\xd9\xd0\xcb\0\x3\0\0\0\0\0\0\0\0\0\0\0\0\a7\0\0\x3\xda\0\0\0\0\0\0\0\0\0\0\a7\0\0\x3\xda\0\0\0\0\x2\0\0\0\a\x80\0\0\0\0\0\0\0\0\0\0\a7\0\0\x3\xda)

[Troubleshooting]
force_raster_widgets=1
ignored_applications=@Invalid()

````

## `~/.config/quill/config.toml`

````toml
# Quill settings. Right-click in Quill to change these with a menu.

[colors]
# Mono, Paper, Ink, Midnight, Phosphor, Amber, Blush, Custom
theme = "Blush"
program_colors = 100

[text]
font = "FreeMono"
font_size = 12
line_height = 100
thickness = 0

[cursor]
# Beam, Block, Underline
cursor_shape = "Beam"
cursor_thickness = 1
# Off, Flash, Pulse
cursor_flash = "Pulse"
cursor_glide = true
cursor_glide_time = 180
cursor_hollow = false

[trail]
trail = true
# Blade, Ribbon, Ghosts
trail_style = "Blade"
# While typing, Always
trail_when = "While typing"
trail_length = 260
trail_width = 75
trail_opacity = 60
trail_glow = 35
trail_sparks = 1
trail_matches_cursor = true

[opening]
opening = false
# Quill, Slice, Fade
opening_style = "Quill"
opening_time = 1000
opening_logo_size = 40

[window]
padding = 28
border_width = 1
opacity = 100
remember_window = true
title_bar = false
menu_size = 100
# 30, 60, 120, 144
frame_rate = "60"

[terminal]
# Cursor only, My shell's
prompt = "My shell's"
greeting = false
shell = ""
start_folder = ""
scrollback = 10000
scroll_speed = 3
copy_on_select = false
middle_click_paste = true
# Off, Flash border
bell = "Flash border"

[about]
check_for_updates = true

````

## `~/.config/waybar/config.jsonc`

````jsonc
// dwm-style bar: Roman-numeral tags, layout symbol, window title, clock
{
  "layer": "top",
  "position": "top",
  "height": 20,
  "spacing": 0,
  "modules-left": ["hyprland/workspaces", "custom/layout", "hyprland/window"],
  "modules-right": ["tray", "pulseaudio", "network", "battery", "clock", "custom/power"],

  // system tray: holds the Blueman Bluetooth icon
  "tray": { "icon-size": 14, "spacing": 6 },

  "hyprland/workspaces": {
    "format": "{icon}",
    "persistent-workspaces": { "*": 9 },
    "on-click": "activate",
    "format-icons": {
      "1": "I", "2": "II", "3": "III", "4": "IV", "5": "V",
      "6": "VI", "7": "VII", "8": "VIII", "9": "IX"
    }
  },
  // dwm's tile layout symbol
  "custom/layout": { "format": "[]=", "tooltip": false },
  "hyprland/window": {
    "format": "{class}",
    "rewrite": { "^(foot|quill)$": "st", "": "" },
    "max-length": 80,
    "separate-outputs": true
  },
  "pulseaudio": {
    "format": "{icon} {volume}%",
    "format-muted": "󰝟 muted",
    "format-icons": { "default": ["󰕿", "󰖀", "󰕾"] },
    "on-click": "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
    "on-click-right": "pavucontrol",
    "on-scroll-up": "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+",
    "on-scroll-down": "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",
    "tooltip-format": "{desc}"
  },
  "network": {
    "interface": "wlan0",
    "format-wifi": "{icon}",
    "format-icons": ["󰤟", "󰤢", "󰤥", "󰤨"],
    "format-ethernet": "󰈀",
    "format-disconnected": "󰖪",
    "format-disabled": "󰖪",
    "tooltip-format-wifi": "{essid} ({signalStrength}%)",
    "tooltip-format-disconnected": "Wi-Fi disconnected",
    "interval": 5
  },
  "battery": {
    "bat": "BAT0",
    "format": "{icon} {capacity}%",
    "format-charging": "󰂄 {capacity}%",
    "format-plugged": "󰚥 {capacity}%",
    "format-icons": ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"],
    "states": { "warning": 25, "critical": 10 },
    "tooltip-format": "{timeTo}",
    "interval": 30
  },
  "clock": {
    "format": "{:%Y-%m-%d %I:%M:%S %p}",
    "interval": 1,
    "tooltip": false
  },
  // power menu: left-click opens lock/suspend/logout/reboot/shutdown
  "custom/power": {
    "format": "⏻",
    "tooltip-format": "Power menu",
    "on-click": "~/.config/waybar/scripts/power-menu.sh"
  }
}

````

## `~/.config/waybar/scripts/power-menu.sh`

````sh
#!/usr/bin/env bash
# dmenu-style power menu for waybar, shown with fuzzel
choice=$(printf '%s\n' "lock" "suspend" "logout" "reboot" "shutdown" \
  | fuzzel --dmenu --prompt "power> " --lines 5 --width 20)

case "$choice" in
  lock)     pidof hyprlock || hyprlock ;;
  suspend)  systemctl suspend ;;
  logout)   hyprctl dispatch exit ;;
  reboot)   systemctl reboot ;;
  shutdown) systemctl poweroff ;;
esac

````

## `~/.config/waybar/style.css`

````css
/* dwm colours: dark bar, light-gray selection, serif-ish mono font */
* {
  font-family: "Nimbus Mono PS", "MesloLGL Nerd Font Propo", monospace;
  font-weight: bold;
  font-size: 13px;
  border: none;
  border-radius: 0;
  min-height: 0;
  box-shadow: none;
}
window#waybar { background: #222222; color: #eeeeee; }

#workspaces button {
  padding: 0 7px;
  margin: 0;
  color: #eeeeee;
  background: transparent;
}
/* dwm marks tags that hold windows with a small square in the top-left corner */
#workspaces button:not(.empty) {
  background-image: linear-gradient(#eeeeee, #eeeeee);
  background-size: 4px 4px;
  background-position: 2px 2px;
  background-repeat: no-repeat;
}
#workspaces button.active { background-color: #bbbbbb; color: #222222; }
#workspaces button.active:not(.empty) {
  background-image: linear-gradient(#222222, #222222);
}
#workspaces button:hover { background-color: #444444; }

#custom-layout { padding: 0 8px; }
#window { padding: 0 8px; }
#pulseaudio, #network, #battery { padding: 0 8px; }
#battery.warning:not(.charging) { color: #e5d6a7; }
#battery.critical:not(.charging) { background: #bbbbbb; color: #222222; }
#clock { padding: 0 8px; }

/* Vertical centring, measured from screenshots: Courier text renders 3px
   high, so it is pushed down; this makes the bar 23px tall. */
#workspaces button, #custom-layout, #window, #clock {
  padding-top: 6px;
  padding-bottom: 0;
}
#pulseaudio, #network, #battery {
  padding-top: 0;
  padding-bottom: 0;
}

/* system tray (Blueman) */
#tray { padding: 0 8px; }
#tray > .needs-attention { background: #bbbbbb; }
#tray menu { background: #222222; color: #eeeeee; }

/* power menu button */
#custom-power { padding: 0 9px; }
#custom-power:hover { background: #444444; }

````

## `~/.config/xsettingsd/xsettingsd.conf`

````ini
Net/CursorBlinkTime 1000
Net/CursorBlink 1
Gdk/UnscaledDPI 98304
Gdk/WindowScalingFactor 1
Gtk/EnableAnimations 1
Gtk/DecorationLayout "icon:minimize,maximize,close"
Net/ThemeName "Breeze-Dark"
Gtk/PrimaryButtonWarpsSlider 1
Gtk/ToolbarStyle 3
Gtk/MenuImages 1
Gtk/ButtonImages 1
Gtk/CursorThemeSize 24
Gtk/CursorThemeName "capitaine-cursors"
Net/SoundThemeName "ocean"
Net/IconThemeName "breeze-dark"
Gtk/FontName "Noto Sans,  10"


````

## `~/.gtkrc-2.0`

````ini
gtk-enable-animations=1
gtk-theme-name="Breeze-Dark"
gtk-primary-button-warps-slider=1
gtk-toolbar-style=3
gtk-menu-images=1
gtk-button-images=1
gtk-cursor-blink-time=1000
gtk-cursor-blink=1
gtk-cursor-theme-size=24
gtk-cursor-theme-name="capitaine-cursors"
gtk-sound-theme-name="ocean"
gtk-icon-theme-name="breeze-dark"
gtk-font-name="Noto Sans,  10"


````

## `void/hyprland.conf (in the repo)`

````ini
# dwm-on-OpenIndiana look for Hyprland 0.49 (classic hyprland.conf syntax).
# Port of ../home/.config/hypr/hyprland.lua for distros without Hyprland 0.57,
# such as Void Linux. Flat gray windows with thin light borders over a landscape,
# no animations, no rounding, no blur, no shadows. dwm-style master layout and keys.
# Void has no systemd: services are started here directly instead.

monitor = , preferred, auto, 1

$terminal = ~/.local/bin/quill
$menu = wmenu-run -f "Nimbus Mono PS Bold 11" -N 222222 -n eeeeee -M 222222 -m eeeeee -S bbbbbb -s 222222

#### autostart ####
# PipeWire starts WirePlumber and pipewire-pulse itself once void/install.sh has
# linked their configs into /etc/pipewire/pipewire.conf.d/.
exec-once = pipewire
exec-once = waybar
exec-once = swaybg -m fill -i ~/Pictures/Wallpapers/hills.jpg
exec-once = mako
# lock on lid close / suspend and on `loginctl lock-session` (Super+Shift+L); needs elogind
exec-once = swayidle -w before-sleep 'loginctl lock-session; sleep 1' lock 'pidof hyprlock || (hyprlock &)'
# polkit agent: Void installs it in /usr/libexec, Arch in /usr/lib/hyprpolkitagent
exec-once = sh -c 'for p in /usr/libexec/hyprpolkitagent /usr/lib/hyprpolkitagent/hyprpolkitagent; do [ -x "$p" ] && exec "$p"; done'
exec-once = gnome-keyring-daemon --start --components=secrets
# Bluetooth tray icon (shows in Waybar's tray)
exec-once = blueman-applet
# exec-once = $terminal -e fish -C "fastfetch -c rice"

env = XCURSOR_THEME,capitaine-cursors
env = XCURSOR_SIZE,24
env = HYPRCURSOR_SIZE,24
# Qt apps (Dolphin etc.) follow the dark Breeze palette from qt6ct, no Plasma needed
env = QT_QPA_PLATFORMTHEME,qt6ct

#### look ####
general {
    layout = master
    gaps_in = 14
    gaps_out = 34
    border_size = 2
    col.active_border = rgb(bbbbbb)
    col.inactive_border = rgb(444444)
    resize_on_border = true
}

decoration {
    rounding = 0
    active_opacity = 1.0
    inactive_opacity = 1.0
    shadow {
        enabled = false
    }
    blur {
        enabled = false
    }
}

animations {
    enabled = false
}

master {
    new_status = master
    mfact = 0.55
}

ecosystem {
    no_update_news = true
    no_donation_nag = true
}

misc {
    disable_hyprland_logo = true
    disable_splash_rendering = true
    force_default_wallpaper = 0
    background_color = rgb(222222)
}

input {
    kb_layout = us
    follow_mouse = 1
    touchpad {
        natural_scroll = false
        tap-to-click = true
    }
}

# Quill restores its last window size, which can make Hyprland float it.
# Floating windows always sit above tiled ones, so keep Quill tiled.
windowrule = tile, class:^(quill)$
windowrule = suppressevent maximize, class:.*

#### keys: dwm defaults plus a few extras ####
$mod = SUPER

bind = $mod SHIFT, Return, exec, $terminal
bind = $mod, Return, exec, $terminal
bind = $mod, P, exec, fuzzel                 # installed apps
bind = $mod SHIFT, P, exec, $menu            # dmenu-style: any command by name
bind = $mod, E, exec, dolphin                # file manager
bind = $mod, C, killactive,
bind = $mod SHIFT, C, killactive,            # dwm's original
bind = $mod SHIFT, Q, exit,
bind = $mod SHIFT, L, exec, loginctl lock-session

bind = $mod, J, layoutmsg, cyclenext
bind = $mod, K, layoutmsg, cycleprev
bind = $mod SHIFT, J, layoutmsg, swapnext
bind = $mod SHIFT, K, layoutmsg, swapprev
bind = $mod, H, layoutmsg, mfact -0.05
bind = $mod, L, layoutmsg, mfact +0.05
bind = $mod, Z, layoutmsg, swapwithmaster master
bind = $mod, I, layoutmsg, addmaster
bind = $mod, D, layoutmsg, removemaster

bind = $mod SHIFT, Space, togglefloating,
bind = $mod, F, fullscreen,
bind = $mod, B, exec, pkill -SIGUSR1 waybar

bind = $mod, 1, workspace, 1
bind = $mod, 2, workspace, 2
bind = $mod, 3, workspace, 3
bind = $mod, 4, workspace, 4
bind = $mod, 5, workspace, 5
bind = $mod, 6, workspace, 6
bind = $mod, 7, workspace, 7
bind = $mod, 8, workspace, 8
bind = $mod, 9, workspace, 9
bind = $mod SHIFT, 1, movetoworkspacesilent, 1
bind = $mod SHIFT, 2, movetoworkspacesilent, 2
bind = $mod SHIFT, 3, movetoworkspacesilent, 3
bind = $mod SHIFT, 4, movetoworkspacesilent, 4
bind = $mod SHIFT, 5, movetoworkspacesilent, 5
bind = $mod SHIFT, 6, movetoworkspacesilent, 6
bind = $mod SHIFT, 7, movetoworkspacesilent, 7
bind = $mod SHIFT, 8, movetoworkspacesilent, 8
bind = $mod SHIFT, 9, movetoworkspacesilent, 9
bind = $mod, Tab, workspace, previous

# Alt+Tab / Alt+Shift+Tab: step through the windows on the current tag only
# (left to right, top to bottom). Never switches to another tag.
bind = ALT, Tab, exec, ~/.config/hypr/scripts/cycle-windows.sh 1
bind = ALT SHIFT, Tab, exec, ~/.config/hypr/scripts/cycle-windows.sh -1

bindm = $mod, mouse:272, movewindow
bindm = $mod, mouse:273, resizewindow

# screenshots to ~/Pictures/Screenshots: whole screen / a region
bind = , Print, exec, grim ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png
bind = SHIFT, Print, exec, grim -g "$(slurp)" ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png

# laptop keys
bindel = , XF86AudioRaiseVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+
bindel = , XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
bindl = , XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
bindl = , XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
bindel = , XF86MonBrightnessUp, exec, brightnessctl -e4 -n2 set 5%+
bindel = , XF86MonBrightnessDown, exec, brightnessctl -e4 -n2 set 5%-

````

## `void/scripts/cycle-windows.sh (in the repo)`

````sh
#!/bin/sh
# Alt+Tab for void/hyprland.conf: focus the next (1) or previous (-1) window on
# the current workspace only, ordered left to right, then top to bottom.
# Same behaviour as the Lua cycle_windows() in hyprland.lua. Needs jq.
step=${1:-1}
ws=$(hyprctl -j activeworkspace | jq '.id') || exit 0
active=$(hyprctl -j activewindow | jq -r '.address // ""')

next=$(hyprctl -j clients | jq -r --argjson ws "$ws" --arg active "$active" --argjson step "$step" '
    [ .[] | select(.mapped and (.hidden | not) and .workspace.id == $ws) ]
    | sort_by(.at[0], .at[1])
    | if length < 2 then empty else
        (map(.address) | index($active)) as $cur
        | if $cur == null then .[0].address
          else .[(($cur + $step) % length + length) % length].address end
      end')

[ -n "$next" ] && hyprctl dispatch focuswindow "address:$next" >/dev/null

````

## `bootloader/theme.conf (in the repo)`

````ini
# >>> illumos-style theme (managed by hypr-rice bootloader/install.sh)
wallpaper: boot():/limine-theme/wallpaper.png
wallpaper_style: stretched
backdrop: F7EED7
term_font: boot():/limine-theme/terminus-8x16.bin
term_font_size: 8x16
term_font_scale: 1x1
term_font_spacing: 0
term_background: ffF7EED7
term_foreground: 333333
term_background_bright: F7EED7
term_foreground_bright: 333333
term_palette: 333333;333333;333333;333333;333333;333333;333333;333333
term_palette_bright: 333333;333333;333333;333333;333333;333333;333333;333333
term_margin: 0
term_margin_gradient: 0
interface_branding:
interface_branding_colour: 333333
interface_help_hidden: yes
interface_help_colour: 333333
interface_help_colour_bright: 000000
# <<< illumos-style theme

````
