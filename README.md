# i3dots

A small, minimal **i3 + polybar + picom** desktop setup for X11 (not Wayland),
with 10 polybar themes, an automatic wallpaper switcher, and a one-command
installer that also handles dependencies.

It is meant to be readable and hackable: no compositor tricks, no icon fonts,
no pywal — just a clean bar, 10px gaps, and a few shell scripts.

```
┌──────────────────────────────────────────────────────────────────────┐
│  1  2  3            14:32          eno1  65%  87%        [tray]      │
└──────────────────────────────────────────────────────────────────────┘
```

---

## Contents

- [What you get](#what-you-get)
- [Requirements](#requirements)
- [Install](#install)
- [Supported distros](#supported-distros)
- [First run](#first-run)
- [Personal setup](#personal-setup)
- [Keybindings](#keybindings)
- [Polybar](#polybar)
- [Themes](#themes)
- [Power menu and lock](#power-menu-and-lock)
- [Screenshots](#screenshots)
- [Notifications](#notifications)
- [Wallpapers](#wallpapers)
- [Repository layout](#repository-layout)
- [Customizing](#customizing)
- [Troubleshooting](#troubleshooting)
- [Uninstall](#uninstall)

---

## What you get

- **i3** — tiling window manager, `Alt` as the default modifier, 10px inner
  gaps.
- **polybar** — one slim bar (26px by default) with workspaces, clock, keyboard
  layout, network, volume, battery and a system tray.
- **picom** — window compositor. The default config is deliberately cheap
  (shadows only, damage tracking); blur, fading and animations are opt-in via
  `Alt+Shift+X` or `picom/picom-heavy.conf`.
- **10 polybar themes** — `gray`, `white`, `black`, `nord`, `gruvbox`,
  `dracula`, `catppuccin`, `solarized`, `rose-pine`, `everforest`.
  Switching a theme recolors **polybar and rofi** together.
- **Power menu** — rofi menu for lock / suspend / logout / reboot / shutdown,
  plus a lock screen in the current theme color.
- **Screenshots** — full screen, region, or active window; saved to
  `~/Pictures/Screenshots` and copied to the clipboard.
- **Notifications** — `dunst` popups in the bottom-right corner by default;
  `Alt+Shift+I` lets you move them to any screen corner or edge, and their
  colors follow the active theme.
- **Scratchpad** — ``Alt+` `` drops down a floating terminal and hides it
  again; it keeps its contents between toggles.
- **Window switcher and cheatsheet** — `Alt+Tab` lists open windows, and
  `Alt+Shift+/` shows a searchable list of every keybinding, generated from
  the i3 config.
- **Quick toggles** — turn gaps, polybar, the compositor, and effects
  (shadows/blur/animations) on/off without editing files or reloading i3.
- **Floating dialogs** — file pickers, dialogs, `pavucontrol`, NetworkManager
  and Bluetooth settings float instead of tiling.
- **Wallpaper switcher** — rofi picker, random mode, remembers the last image
  and restores it at login.
- **Installer** — detects your distro, installs packages with `sudo` / `doas` /
  `run0`, backs up old configs, and symlinks everything into place.
- **Personal setup** — `./setup.sh` adapts the defaults to your keyboard,
  modifier, terminal and screen; `./doctor.sh` checks the result. Choices live
  outside the repo, so updates keep them.

The configs work on any distro with X11; only the package installation is
distro-specific.

---

## Requirements

You need a working **X11 session** (Xorg). This setup does **not** work on
Wayland, because i3, polybar and picom are all X11 programs.

Packages used by the configs:

| Purpose | Packages |
| --- | --- |
| Window manager | `i3` |
| Bar | `polybar` |
| Compositor | `picom` |
| Launcher / menus / theme picker | `rofi` |
| Terminal | `kitty` (or `foot`, `alacritty`, `xterm`) |
| Wallpaper | `feh` or `xwallpaper` |
| Wallpaper previews | Python Pillow, or `gdk-pixbuf-thumbnailer` |
| Screenshots | `xfce4-screenshooter` (or `maim` + `slop`) |
| Notifications | `dunst` |
| Lock screen | `i3lock` + `xss-lock` |
| Session helpers | `dex` |
| Network tray | `nm-applet` (NetworkManager) |
| Keyboard layout | `setxkbmap` |
| Volume | `pactl` (PulseAudio or PipeWire's pulse layer) |
| Font | DejaVu Sans Mono |

`install.sh` installs all of the above for your distro. If it can't detect your
package manager, see [Supported distros](#supported-distros).

`xfce4-screenshooter` can save and copy to the clipboard itself. If you use
the `maim` fallback, install `xclip` for clipboard support.

---

## Install

```sh
git clone <this-repo> ~/i3dots     # or copy the folder to ~/i3dots
cd ~/i3dots
./install.sh
```

The installer will:

1. Detect your package manager and install missing dependencies.
2. Move existing configs to `~/.dotfiles-backup-<date>/`.
3. Symlink the configs:

   | From | To |
   | --- | --- |
   | `i3/` | `~/.config/i3` |
   | `polybar/` | `~/.config/polybar` |
   | `picom/` | `~/.config/picom` |
   | `rofi/` | `~/.config/rofi` |
   | `dunst/` | `~/.config/dunst` |
   | `i3/scripts/wallpaper.sh` | `~/.local/bin/wallpaper` |
   | `setup.sh` | `~/.local/bin/i3dots-setup` |
   | `doctor.sh` | `~/.local/bin/i3dots-doctor` |

4. Makes the shell scripts executable.
5. Creates the default theme (`gray`) on first run.
6. Offers the per-user setup wizard (modifier, keyboard, terminal, bar, theme).
7. Copies `wallpapers/*` into your wallpaper folder (default
   `~/Pictures/wall`; copied, not symlinked).

Because the configs are **symlinked**, editing `~/.config/i3/config` edits
`~/i3dots/i3/config` and vice versa. That makes the repo your live config.
Personal choices are kept in separate generated files (see
[Personal setup](#personal-setup)), so they never dirty the repo.

### Installer options

```sh
./install.sh              # install packages + link configs + offer setup
./install.sh --no-deps    # link configs only
./install.sh --deps-only  # install packages only
./install.sh --setup      # force the setup wizard
./install.sh --no-setup   # skip the setup wizard
./install.sh --help
```

### Privilege escalation

Root commands are run with the first tool that works, in this order:

1. `sudo`
2. `doas`
3. `run0`

If you are already root, none is used. If none of them work, run the installer
as root or install one of them. This is why the installer also works on Gentoo
systems that only have `doas`.

---

## Supported distros

`install.sh` auto-detects these package managers:

| Distro family | Package manager | Status |
| --- | --- | --- |
| Arch, EndeavourOS, CachyOS, Manjaro… | `pacman` | Supported |
| Debian, Ubuntu, Mint, Pop!_OS, Kali… | `apt-get` | Supported |
| Fedora, Nobara, RHEL-like with `dnf` | `dnf` | Supported |
| Void Linux | `xbps-install` | Supported |
| Gentoo, Funtoo | `emerge` | Supported, see note below |

**Gentoo note:** polybar and picom need the correct USE flags (X, i3,
pulseaudio, etc.). The installer only runs `emerge --noreplace`; setting USE
flags is up to you in `/etc/portage/package.use`.

**Other distros** (openSUSE, Alpine, NixOS, Slackware…): the installer
stops and prints the list of packages to install manually. After installing
them, run `./install.sh --no-deps` to link the configs.

---

## First run

After `./install.sh`:

```sh
i3-msg reload        # or press Alt+Shift+C inside i3
```

If i3 isn't running yet, log out and choose i3 as your session in your display
manager (or start it from a TTY with `startx` after configuring `~/.xinitrc`).

The wallpaper is restored on login. If `~/Pictures/wall` is empty, set one:

```sh
wallpaper --random
```

Add `exec i3` to `~/.xinitrc` if you start X manually.

---

## Personal setup

The configs ship with sensible defaults, but most people want their own
keyboard layout, modifier, or terminal. Run:

```sh
./setup.sh          # or: i3dots-setup
```

It asks for:

| Setting | Default |
| --- | --- |
| Keyboard layout(s) | `us` |
| Layout switch option | `grp:win_space_toggle` |
| Modifier | `Alt` (or `Super`) |
| Terminal | detected, else `kitty` |
| Bar height / font size | `26` / `9` |
| Battery module | shown only if a battery is found |
| Wallpaper folder | `~/Pictures/wall` |
| Default theme | current theme, else `gray` |

Press Enter to keep the value in brackets. The wizard is safe to re-run: it
shows your current values as the defaults.

Your answers are written to files **outside the repo**, so updates never
overwrite them:

| File | Used by |
| --- | --- |
| `~/.config/i3dots/settings.sh` | `launch.sh`, `wallpaper.sh`, `scratchpad.sh`, `keyboard.sh` |
| `~/.config/i3/local.conf` | i3 (modifier and terminal, via `include`) |
| `~/.config/rofi-local.rasi` | rofi's terminal |

Non-interactive use (for scripts or a fresh machine):

```sh
./setup.sh --yes
./setup.sh --layout us,ru --mod super --terminal foot \
           --bar-height 30 --bar-font 10 --theme nord --no-battery
./setup.sh --help
```

`./install.sh --setup` forces the wizard; `./install.sh --no-setup` skips it.
On a first run with a terminal, the installer offers to start it.

### Doctor

Check your installation at any time:

```sh
./doctor.sh         # or: i3dots-doctor
```

It checks required commands, config symlinks, that i3/rofi configs parse, the
active theme, the wallpaper folder, and whether polybar/picom/dunst are
running. Add `i3dots-doctor` to your `PATH` if you want to run it by name.

---

## Keybindings

The modifier is **Alt** by default. (`Mod1`; run `./setup.sh` and choose
`Super` to use the Windows key instead.)

### Applications

| Keys | Action |
| --- | --- |
| `Alt+Enter` | Terminal (configured in `setup.sh`) |
| `Alt+D` | App launcher (`rofi -show drun`) |
| `Alt+Tab` | Window switcher (`rofi -show window`) |
| ``Alt+` `` | Toggle floating scratchpad terminal |
| `Alt+Q` | Close focused window |
| `Print` | Full screenshot (save + copy) |
| `Shift+Print` | Screenshot a region |
| `Alt+Print` | Screenshot the active window |

### Focus and moving windows

| Keys | Action |
| --- | --- |
| `Alt+J` / `Alt+K` / `Alt+L` / `Alt+;` | Focus left / down / up / right |
| `Alt+←` / `Alt+↓` / `Alt+↑` / `Alt+→` | Same, with arrow keys |
| `Alt+Shift+J/K/L/;` | Move window left / down / up / right |
| `Alt+Shift+←/↓/↑/→` | Same, with arrow keys |
| `Alt+A` | Focus parent container |
| `Alt+Space` | Toggle focus between tiling and floating |

### Layout

| Keys | Action |
| --- | --- |
| `Alt+H` | Split horizontally |
| `Alt+V` | Split vertically |
| `Alt+F` | Toggle fullscreen |
| `Alt+S` | Stacking layout |
| `Alt+W` | Tabbed layout |
| `Alt+E` | Toggle split layout |
| `Alt+Shift+S` | Toggle floating |
| `Alt+R` | Enter resize mode |

### Resize mode

Enter with `Alt+R`. Use `J` / `K` / `L` / `;` or the arrow keys to resize.
Press `Enter`, `Escape`, or `Alt+R` to leave.

### Workspaces

| Keys | Action |
| --- | --- |
| `Alt+1` … `Alt+9`, `Alt+0` | Switch to workspace 1…10 |
| `Alt+Shift+1` … `Alt+Shift+0` | Move window to workspace 1…10 |

### Session and extras

| Keys | Action |
| --- | --- |
| `Alt+Shift+C` | Reload i3 config |
| `Alt+Shift+R` | Restart i3 (keeps layout) |
| `Alt+Escape` | Lock the screen |
| `Alt+Shift+E` | Power menu (lock / suspend / logout / reboot / shutdown) |
| `Alt+Shift+W` | Random wallpaper |
| `Alt+Shift+Q` | Wallpaper menu (preview grid) |
| `Alt+Shift+T` | Theme picker |
| `Alt+Shift+/` | Keybinding cheatsheet |
| `Alt+Shift+I` | Notification position picker |
| `Alt+Shift+G` | Toggle gaps |
| `Alt+Shift+B` | Show/hide polybar |
| `Alt+Shift+P` | Compositor on/off (for games, screen sharing) |
| `Alt+Shift+X` | Cycle effects: light → off → full |
| `Alt+Shift+M` / `Alt+Shift+N` | Volume up / down |
| `XF86AudioRaiseVolume` / `LowerVolume` | Volume keys |
| `XF86AudioMute` / `XF86AudioMicMute` | Mute speaker / microphone |

Mouse: hold `Alt` and drag a window to move it.

---

## Polybar

The bar is intentionally minimal and icon-free:

- **Left:** i3 workspaces (focused has an accent underline)
- **Center:** time; **click it** to toggle the date
- **Right:** keyboard layout, network, volume, battery, system tray
  - Keyboard layout: current XKB group (`us` / `ru`); follows `setxkbmap`
  - Network: prints the Wi-Fi SSID, interface name, or `offline`
  - Volume: **scroll** to change, **left-click** to mute; updates instantly via
    `pactl subscribe`, uses `wpctl` (PipeWire) as a fallback, and stays visible
    as `vol` if the audio server is briefly unavailable
  - Battery: shows `82%`, or `82% +` while charging; hidden if there is no battery

The network, volume and battery modules use small scripts, so the same config
works on laptops and desktops, on PulseAudio and PipeWire, without editing.
The volume module is a `custom/script` on purpose: `internal/pulseaudio` can
make polybar drop the label (or fail to build the bar) on NixOS/Void when the
sink or libpulse support is missing.

Files:

```
polybar/
├── config.ini          # bar + module definitions
├── launch.sh           # starts one bar per monitor
├── theme.ini           # current theme (included by config.ini)
├── scripts/
│   ├── battery.sh      # auto-detects the battery
│   ├── network.sh      # auto-detects the active interface
│   ├── volume.sh       # PulseAudio/PipeWire volume with a fallback label
│   └── theme.sh        # theme switcher
└── themes/             # 10 themes
```

Reload after manual edits:

```sh
~/.config/polybar/launch.sh
```

### Tray

`tray-position = right` is enabled, so NetworkManager's `nm-applet` has
somewhere to live. If you don't use a tray, set `tray-position = none` in
`polybar/config.ini`.

---

## Performance and effects

The defaults are tuned to stay light on old laptops and VMs:

- **picom** ships a cheap config: GLX with `use-damage = true`, small shadows,
  and **no blur, fading or animations**. `use-damage = false` (the old default)
  forced a full-screen repaint every frame; that was the main source of CPU
  load.
- **Polybar** polls the clock every 10s, the battery every 60s, and avoids the
  `internal/pulseaudio` module (see above). The bar uses `wm-restack = i3` so
  i3 keeps it stacked correctly instead of letting it lag behind windows.

Effects are switchable at runtime with `Alt+Shift+X`, which cycles:

| Mode | What runs |
| --- | --- |
| `light` (default) | shadows only |
| `off` | bare compositor (no shadows/blur/fading), still tear-free |
| `full` | blur, fading and window animations |

The state is kept in `~/.cache/i3-dots/effects`, so it survives reloads. To use
full effects permanently, run `toggle.sh effects` twice, or copy
`picom/picom-heavy.conf` over `picom/picom.conf`. To stop compositing entirely,
use `Alt+Shift+P`.

If the bar still feels heavy, set `tray-position = none` and remove modules you
don't need from `modules-right` in `polybar/config.ini`.

---

## Themes

Available themes:

| Name | Look |
| --- | --- |
| `gray` | Neutral dark (default) |
| `white` | Light background |
| `black` | Pure black |
| `nord` | Cool blue/gray |
| `gruvbox` | Warm retro |
| `dracula` | Purple/pink dark |
| `catppuccin` | Soft pastel dark |
| `solarized` | Solarized dark |
| `rose-pine` | Muted purple dark |
| `everforest` | Green/forest dark |

Switch themes:

```sh
~/.config/polybar/scripts/theme.sh nord
```

Or press `Alt+Shift+T` for a rofi menu.

Each theme is a tiny file in `polybar/themes/`:

```ini
[color]
background = #1c1c1c
foreground = #d0d0d0
background-alt = #2a2a2a
primary = #b8b8b8
muted = #7a7a7a
urgent = #e06c75
```

Switching copies the chosen theme to `polybar/theme.ini`, which
`polybar/config.ini` includes, and regenerates `rofi/colors.rasi` so rofi
(launcher, theme picker, power menu, wallpaper picker) matches the bar.
To make your own theme, copy one of these files, change the colors, and run
`theme.sh <your-theme>`.

When you pick a theme with `Alt+Shift+T`, a second rofi prompt asks **“use theme
wallpaper?”** with **Yes / No**:

- **Yes** applies the wallpaper assigned to that theme.
- **No** keeps your current wallpaper.

The mapping lives in `polybar/themes/wallpapers.conf`:

```ini
nord = bg_5.jpg
gruvbox = bg_29.jpg
```

Names are looked up in `~/Pictures/wall` first, then in the repo
`wallpapers/` directory. Absolute paths also work. Edit that file to choose a
different image per theme, or delete a line to skip the prompt for that theme.
Running `theme.sh <name>` with an argument does not prompt, so scripts stay
non-interactive.

`rofi/config.rasi` contains the layout/style and imports `colors.rasi`. Edit
the layout there if you want a different rofi look. The wallpaper picker uses
its own layout, `rofi/wallpaper.rasi`.

---

## Power menu and lock

`Alt+Shift+E` opens a rofi menu with:

- **Lock** — `i3lock` in the current theme's background color
- **Suspend** — locks, then `loginctl` / `systemctl` / `doas zzz`
- **Logout** — exits i3
- **Reboot** — `loginctl` / `systemctl` / `doas`
- **Shutdown** — same, with `poweroff`

`Alt+Escape` locks immediately. The same lock script is used by `xss-lock`, so
locking on suspend gets the theme color too.

Scripts: `i3/scripts/powermenu.sh`, `i3/scripts/lock.sh`.

---

## Screenshots

| Key | Mode |
| --- | --- |
| `Print` | Full screen |
| `Shift+Print` | Select a region |
| `Alt+Print` | Active window |

Screenshots are saved to `~/Pictures/Screenshots/Screenshot_<date>_<time>.png`
and copied to the clipboard. A desktop notification from dunst confirms it.

It uses `xfce4-screenshooter` when available (it can save and copy in one go)
and falls back to `maim` + `slop`; the `maim` path needs `xclip` for clipboard
support and `xdotool` for window mode.

Script: `i3/scripts/screenshot.sh`.

---

## Notifications

Notifications use **dunst**. They appear in the **bottom-right** corner by
default, fade in, and use the same colors as the current polybar/rofi theme.

Change the position:

- Press `Alt+Shift+I` and pick a spot, or
- run the script with a position:

```sh
~/.config/i3/scripts/notify-position.sh top-center
~/.config/i3/scripts/notify-position.sh bottom-left
```

Valid positions:

```
top-left      top-center      top-right
left-center   center          right-center
bottom-left   bottom-center   bottom-right
```

The choice is written to `origin` in `~/.config/dunst/dunstrc`, so it survives
reboots. The same file controls width, timeout, font, frame width, history size,
mouse actions and more.

The block between the `i3dots theme` markers in `dunstrc` is regenerated by
`polybar/scripts/theme.sh`; edit the rest of the file freely.

Dunst is started at login by `i3/scripts/notifyd.sh`. If another notification
daemon (for example `notification-daemon`) is running, the script stops it
first so dunst can take over. Useful commands:

```sh
dunstctl history      # show recent notifications
dunstctl close-all    # close everything on screen
dunstctl reload       # reload the config
```

Scripts: `i3/scripts/notifyd.sh`, `i3/scripts/notify-position.sh`.

---

## Wallpapers

Wallpapers live in **`~/Pictures/wall`** by default. The installer copies
everything from `~/i3dots/wallpapers/` there, skipping files that already exist.
Run `./setup.sh` to use a different folder; the choice is stored in
`WALLPAPER_DIR` in `~/.config/i3dots/settings.sh`.

Usage:

```sh
wallpaper             # pick with a preview grid (also Alt+Shift+Q)
wallpaper --random    # random image (also Alt+Shift+W)
wallpaper --set FILE  # use a specific image
wallpaper --restore   # restore the last one (used at login)
wallpaper --dir DIR   # pick from another directory
```

The picker shows a thumbnail grid in rofi. Thumbnails are generated once and
cached in `~/.cache/wallpaper-thumbs`, so later opens are instant. Previews use
Python Pillow when available, then `gdk-pixbuf-thumbnailer`; without either, the
picker falls back to a plain text list.

Each theme can have its own wallpaper. After choosing a theme you are asked
**Yes / No**; see [Themes](#themes) and `polybar/themes/wallpapers.conf`.

The last wallpaper is saved in `~/.cache/wallpaper`. At login, i3 runs
`wallpaper --restore`, which falls back to a random image if the cached file is
gone.

Supported formats: jpg, jpeg, png, webp, bmp. It uses `feh` if available and
falls back to `xwallpaper`. Override the directory with:

```sh
WALLPAPER_DIR=~/somewhere wallpaper --random
```

To sync new wallpapers into the repo so a fresh install has them:

```sh
cp ~/Pictures/wall/* ~/i3dots/wallpapers/
```

---

## Repository layout

```
i3dots/
├── install.sh                  # installer
├── setup.sh                    # per-user setup wizard (modifier, keyboard…)
├── doctor.sh                   # installation checks
├── README.md
├── i3/
│   ├── config                  # i3 window manager config
│   └── scripts/
│       ├── cheatsheet.sh       # searchable keybinding list
│       ├── keyboard.sh         # applies the configured layout
│       ├── lock.sh             # lock screen (theme color)
│       ├── notify-position.sh  # notification position picker
│       ├── notifyd.sh          # starts dunst at login
│       ├── picom-guard.sh      # start picom only if absent
│       ├── picom-config.sh     # pick light/full/off picom config
│       ├── powermenu.sh        # rofi power menu
│       ├── scratchpad.sh       # floating scratchpad terminal
│       ├── screenshot.sh       # screenshots + clipboard
│       ├── toggle.sh           # gaps / polybar / picom / effects toggles
│       └── wallpaper.sh        # wallpaper picker with previews
├── dunst/
│   └── dunstrc                 # notification config (position, colors)
├── picom/
│   ├── picom.conf              # lightweight default (shadows only)
│   └── picom-heavy.conf        # opt-in blur + fading + animations
├── polybar/
│   ├── config.ini
│   ├── launch.sh
│   ├── theme.ini               # active theme
│   ├── scripts/
│   │   ├── battery.sh
│   │   ├── network.sh
│   │   ├── volume.sh           # PulseAudio/PipeWire volume with fallback
│   │   └── theme.sh            # theme switcher (polybar + rofi + dunst)
│   └── themes/                 # 10 color themes + wallpapers.conf
├── rofi/
│   ├── config.rasi             # rofi layout/style
│   ├── wallpaper.rasi          # wallpaper preview grid
│   └── colors.rasi             # generated by theme.sh
└── wallpapers/                 # wallpapers copied to ~/Pictures/wall
```

---

## Customizing

Some common edits:

- **Change the modifier** — run `./setup.sh` and choose `Super`, or edit
  `set $mod Mod4` in `~/.config/i3/local.conf`.
- **Gaps** — `gaps inner 10` and `gaps outer 5` in `i3/config`.
- **Bar height/font** — run `./setup.sh`, or set `BAR_HEIGHT` / `BAR_FONT` in
  `~/.config/i3dots/settings.sh`.
- **Bar contents** — `modules-left`, `modules-center`, `modules-right` in
  `polybar/config.ini`. The battery module is appended by `launch.sh` based on
  `BAR_BATTERY` in `settings.sh`.
- **Keyboard layout** — run `./setup.sh`, or set `KBD_LAYOUT` and
  `KBD_OPTIONS` in `~/.config/i3dots/settings.sh` (`keyboard.sh` applies them).
- **Terminal** — run `./setup.sh`, or set `TERMINAL` in `settings.sh` and
  `$term` in `~/.config/i3/local.conf`.
- **Autostart programs** — the `exec` lines at the top of `i3/config`.
- **Add a theme** — copy a file from `polybar/themes/`, edit the colors.
  `theme.sh` also regenerates the rofi and dunst palettes from it.
- **Rofi look** — layout and sizes in `rofi/config.rasi`.
- **Notification position** — `Alt+Shift+I`, or `origin` in
  `dunst/dunstrc`.
- **Notification look** — width, font, timeouts, mouse actions and history in
  `dunst/dunstrc`.
- **Theme wallpapers** — map each theme to an image in
  `polybar/themes/wallpapers.conf`.
- **Wallpaper picker look** — thumbnail size, columns and colors in
  `rofi/wallpaper.rasi`.
- **Power menu entries** — `i3/scripts/powermenu.sh`.
- **Screenshot behavior** — `i3/scripts/screenshot.sh`.
- **Scratchpad app** — set `TERMINAL` in `~/.config/i3dots/settings.sh` (or run
  `./setup.sh`).
- **Toggle gaps values** — `i3/scripts/toggle.sh` and the `gaps` lines in
  `i3/config`.
- **Cheatsheet text** — it is generated from `bindsym` lines in `i3/config`,
  so it updates automatically when you change keybindings.
- **Floating apps** — the `for_window` rules near the top of `i3/config`.
- **Add wallpapers** — drop images in `~/Pictures/wall` (and optionally
  `~/i3dots/wallpapers/` to keep them in the repo).

After editing i3: `Alt+Shift+C`. After editing polybar:
`~/.config/polybar/launch.sh`.

---

## Troubleshooting

**Polybar doesn't start.**
Run it in the foreground to see the error:

```sh
polybar main -c ~/.config/polybar/config.ini
```

A common cause is a missing theme file; run
`~/.config/polybar/scripts/theme.sh gray`.

**Polybar is laggy or the workspace labels vanish (NixOS, Void).**
Make sure the bar is running from `polybar/launch.sh` (which uses
`wm-restack = i3`) rather than a bare `polybar` call. If it still lags, set
`tray-position = none` and drop unused modules from `modules-right`. A bar
process that was killed by a failing module disappears completely; the shipped
config avoids the most common cause by not using `internal/pulseaudio`.

**The volume module disappears or shows `vol`.**
This is intentional: `polybar/scripts/volume.sh` keeps a label instead of
letting polybar drop the module. `vol` means neither `pactl` nor `wpctl` could
reach an audio server at that moment (PipeWire/PulseAudio restarting, or no
session bus). The label recovers by itself within a couple of seconds. Install
`pulseaudio-utils` (`pactl`) or `wireplumber`/`pipewire` (`wpctl`) for full
controls.

**The desktop feels heavy / fans spin up.**
Press `Alt+Shift+X` until the notification says **Effects: off**, or
`Alt+Shift+P` to stop the compositor. The default config already has no blur or
animations; if you copied `picom-heavy.conf` into place, switch back to
`picom/picom.conf`.

**No tray icons / NetworkManager icon.**
`nm-applet` must be running (`exec --no-startup-id nm-applet`). Make sure
NetworkManager is enabled and `tray-position` isn't `none`.

**The theme picker is empty.**
`polybar/themes/*.ini` is missing, or rofi isn't installed.

**Wallpaper doesn't change.**
Make sure `feh` or `xwallpaper` is installed, and that `~/Pictures/wall`
contains images.

**The wallpaper picker has no previews.**
Install Python Pillow or `gdk-pixbuf-thumbnailer`. Thumbnails are cached in
`~/.cache/wallpaper-thumbs`; delete that directory after changing an image to
force regeneration.

**No “use theme wallpaper?” prompt.**
The prompt only appears when you pick a theme interactively (`Alt+Shift+T`), not
when running `theme.sh <name>`. The theme must also have an entry in
`polybar/themes/wallpapers.conf` and the image must exist.

**No battery shown.**
There is no battery in `/sys/class/power_supply` (desktop or VM), or the
battery name is unusual. The module hides itself when it can't find one.

**No network shown.**
The script needs the `ip` command (iproute2). Wi-Fi names also need `nmcli`.

**Volume keys do nothing.**
The keys call `polybar/scripts/volume.sh`, which uses `pactl` (PulseAudio) or
`wpctl` (PipeWire). Install `pulseaudio-utils` or `wireplumber`/`pipewire`. If
the bar shows `vol`, no audio server is reachable at that moment.

**Screenshots fail.**
Install `xfce4-screenshooter` (preferred) or `maim` + `slop`. For window
screenshots with `maim`, install `xdotool`; for clipboard copying with `maim`,
install `xclip`.

**The power menu does nothing.**
Check that rofi is installed. Suspend/reboot/shutdown use `loginctl`
(elogind/systemd), then `systemctl`, then `doas`. If none of those work for
your init system, edit `i3/scripts/powermenu.sh`.

**Notifications don't appear or don't move.**
Dunst must be installed and running:

```sh
dunst --version
pgrep -x dunst
~/.config/i3/scripts/notifyd.sh
```

If another daemon owns `org.freedesktop.Notifications`, `notifyd.sh` stops it;
you can also log out and back in. Check the chosen position with
`grep origin ~/.config/dunst/dunstrc`, then reload with `dunstctl reload`. If
dunst reports a config error, run it in the foreground to see it:

```sh
dunst -config ~/.config/dunst/dunstrc
```

**Dunst notifications are the wrong color after a theme change.**
`theme.sh` regenerates the marked theme block in `dunst/dunstrc`. Make sure
the `# >>> i3dots theme` markers are still present, then run
`dunstctl reload`.

**The keyboard layout module is empty (or my layout/modifier didn't change).**
Run `./setup.sh`, choose the layout, then reload i3 (`Alt+Shift+C`). The
settings are applied by `i3/scripts/keyboard.sh` from
`~/.config/i3dots/settings.sh`; check that file if you edited it by hand.
`setxkbmap` must be installed and `keyboard.sh` must be executable.

**I ran setup but nothing changed.**
Some settings need a reload/restart: i3 for the modifier, terminal and layout
(`Alt+Shift+C`); `polybar/launch.sh` for the bar; `theme.sh <name>` for the
theme. `./doctor.sh` reports missing files and parse errors.

**The scratchpad does not appear.**
The scratchpad launches the terminal set in `TERMINAL` (default `kitty`). Make
sure that terminal is installed, or re-run `./setup.sh`. The window is
identified by the `scratchpad` class, so keep the class arguments in
`i3/scripts/scratchpad.sh` if you customize it further.

**Selecting a screenshot region blurs the whole screen.**
Screenshot tools create a fullscreen transparent overlay while you select an
area, and picom was blurring the desktop behind it. `xfce4-screenshooter` and
`slop` are already excluded from blur in `picom/picom-heavy.conf` (the default
config does not blur at all). If you use another tool (flameshot, maim,
spectacle…), add its window class to `blur-background-exclude`, e.g.:

```ini
"class_g *= 'flameshot'"
```

**Icons/symbols look wrong.**
There are intentionally no icon fonts; only DejaVu Sans Mono is used. Install
`ttf-dejavu`/`fonts-dejavu` if text looks broken.

**I'm on Wayland.**
This setup is X11-only. Use an Xorg session, or look for Wayland equivalents
(sway, waybar, etc.).

---

## Uninstall

```sh
rm ~/.config/i3 ~/.config/polybar ~/.config/picom ~/.config/rofi ~/.config/dunst \
   ~/.local/bin/wallpaper ~/.local/bin/i3dots-setup ~/.local/bin/i3dots-doctor
rm -rf ~/.config/i3dots
rm -f ~/.config/i3/local.conf ~/.config/rofi-local.rasi
```

Then restore your old configs from the newest `~/.dotfiles-backup-*` directory:

```sh
ls -d ~/.dotfiles-backup-*        # find the backup
mv ~/.dotfiles-backup-<date>/i3 ~/.config/i3
mv ~/.dotfiles-backup-<date>/polybar ~/.config/polybar
mv ~/.dotfiles-backup-<date>/picom ~/.config/picom
mv ~/.dotfiles-backup-<date>/rofi ~/.config/rofi
mv ~/.dotfiles-backup-<date>/dunst ~/.config/dunst
```

Wallpapers in `~/Pictures/wall` and the `~/i3dots` folder are not removed.

---

## Notes

- Everything is X11; there is no Wayland support.
- The default keyboard layout is plain US; run `./setup.sh` to set your own
  layouts and toggle key (the config no longer assumes a US/RU layout).
- Tested on Gentoo with i3 4.25, polybar, picom, rofi and elogind.
- No icon fonts and no pywal — just shell scripts, polybar and plain text.
  The built-in theme engine generates the rofi palette from the same theme file.
