# dotfiles

A macOS-style Arch Linux desktop on Hyprland (Lua config), managed with [chezmoi](https://www.chezmoi.io/).
Built and used on a ThinkPad T480 (1366x768).

![Desktop with widgets and menu bar](docs/screenshots/desktop.webp)

## Features

- **Menu bar** with per-app menus, status icons and clock.
- **Control Center**: Wi-Fi, Bluetooth, sound, brightness, media, Focus.
- **Notifications**: banners, grouped history, Do Not Disturb.
- **Mission Control** and persistent desktops: drag windows between them, reorder them, pin apps to one.
- **Desktop widgets**: clock, calendar, weather, batteries, system, now playing, reminders.
- **Settings app** for windows, appearance, displays, menu bar, battery and more.
- **Spotlight-style launcher** (Vicinae) and a **clipboard grid** with thumbnails.
- **Lock screen with a depth effect**: a local model cuts out the wallpaper subject and draws it over the clock.
- **Battery safety**: warnings at 20/10/5/3%, Power Saver at 20%, suspend at 3%, optional 80% charge limit.
- **Wallpaper colors everywhere** via matugen (Hyprland, shell, kitty, Vicinae, GTK, Qt/KDE, lock screen).
- **Default apps**: Dolphin, Gwenview, Okular, Haruna, Ark.

## Screenshots

| Control Center | Mission Control |
|---|---|
| ![Control Center](docs/screenshots/control-center.webp) | ![Mission Control](docs/screenshots/mission-control.webp) |
| **Launcher** | **Notifications** |
| ![Launcher](docs/screenshots/spotlight.webp) | ![Notification Center](docs/screenshots/notifications.webp) |
| **Settings: Appearance** | **Settings: Desktop & Windows** |
| ![Appearance settings](docs/screenshots/settings-appearance.webp) | ![Window settings](docs/screenshots/settings-windows.webp) |
| **Lock screen** | **Battery menu** |
| ![Lock screen](docs/screenshots/lock-screen.webp) | ![Battery menu](docs/screenshots/battery-menu.webp) |

Taken on virtual (headless) outputs with demo data. The launcher shot was taken without background blur and
with compact mode off. Wallpapers belong to their artists and are not in this repo.

## Stack

| Part | Tool |
|---|---|
| Compositor | Hyprland, Lua config |
| Shell (bar, panels, widgets, Settings) | quickshell |
| Colors | matugen |
| Wallpaper daemon | awww |
| Launcher and clipboard history | Vicinae |
| Lock and idle | hyprlock, hypridle |
| Login screen | custom SDDM theme |
| Dotfile manager | chezmoi |

## Install

> **Not tested on a fresh install.** The one-time package script has never run on a clean machine.
> Read the files before you apply them.

```sh
chezmoi init KamalSDhami
chezmoi diff     # review first
chezmoi apply
```

`apply` runs `run_once_after_install-packages.sh`, which installs `~/.config/packages/pacman.txt` (sudo) and,
if `yay` or `paru` exists, `aur.txt`. Then, by hand:

```sh
systemctl --user enable hyprpolkitagent vicinae theme-apply hypridle
sudo systemctl enable --now tuned                    # Power Mode (tuned-ppd starts on demand)
lock-depth setup                                     # lock screen depth effect, downloads about 400 MB of models
sudo ~/.local/share/chezmoi/system/sddm/install.sh   # optional login theme
```

Put images in `~/Pictures/Wallpapers` (subfolders are moods), then run `wallpaper random`.

Change these for your machine: `/home/kamal` paths (hyprlock, qt5ct, hyprqt6engine, Settings launcher),
the name on the lock screen, and the weather city (right-click a widget, Edit Widgets).

## Keybinds (SUPER = Windows key)

From [keybinds.lua](dot_config/hypr/conf/keybinds.lua) and [clipboard.lua](dot_config/hypr/conf/clipboard.lua).

| Keys | Action |
|---|---|
| SUPER + Return / E | terminal / file manager |
| SUPER + Space | launcher |
| SUPER + V | clipboard history (list) |
| SUPER + SHIFT + V | clipboard grid |
| SUPER + W / SHIFT + W | wallpaper picker / random wallpaper |
| SUPER + L | lock |
| SUPER + SHIFT + E | power menu |
| SUPER + C | Control Center |
| SUPER + N / SHIFT + N | Notification Center / Do Not Disturb |
| SUPER + D | show or hide widgets |
| SUPER + Tab, XF86LaunchA | Mission Control |
| SUPER + Q | close window |
| SUPER + F | fullscreen, app keeps tabs and toolbar |
| SUPER + ALT + F | true fullscreen |
| SUPER + M | maximize under the bar |
| SUPER + SHIFT + F | toggle floating |
| SUPER + P / J | pseudo-tile / toggle split |
| SUPER + arrows | focus |
| SUPER + SHIFT + arrows | move window |
| SUPER + CTRL + arrows | resize window |
| SUPER + left / right drag | move / resize window |
| SUPER + 1..0 | go to desktop |
| SUPER + SHIFT + 1..0 | move window to desktop |
| SUPER + ALT + left/right | previous / next desktop (add SHIFT to take the window) |
| SUPER + CTRL + D / Q | new / remove desktop |
| SUPER + scroll | next / previous desktop |
| SUPER + S / ALT + S | scratchpad / send window to it |
| SUPER + SHIFT + S, Print | screenshot area |
| SHIFT + Print / CTRL + Print | screenshot screen / window |
| Volume, mic, brightness, media keys | wpctl, brightnessctl, playerctl |

Touchpad: 3 fingers left/right switches desktops, up/down opens or closes Mission Control.

## Known limits

- The SDDM theme has not been checked on a real login.
- Battery actions were tested with simulated levels, not a real drain.
- Wi-Fi join/forget and Bluetooth pairing from the Settings app are untested.
- Already-open app windows may keep old colors until reopened.
- `system/battery/install.sh` (optional, sudo) makes UPower suspend instead of power off at critical level.

## Layout

```
dot_config/hypr/            hyprland.lua, conf/*.lua, hyprlock, hypridle
dot_config/quickshell/      menu bar, panels, notifications, Mission Control, widgets, clipboard
dot_config/hypr-settings/   Settings app
dot_config/matugen/         color templates
dot_config/vicinae/         launcher settings
dot_config/packages/        package lists
dot_local/bin/              wallpaper, screenshot, lock-depth and other scripts
system/                     SDDM theme and battery drop-in, installed by script
```

## Credits

[Hyprland](https://hypr.land), [quickshell](https://quickshell.org), [matugen](https://github.com/InioX/matugen),
[Vicinae](https://github.com/vicinaehq/vicinae), [awww](https://codeberg.org/LGFae/awww),
[Phosphor icons](https://phosphoricons.com) (MIT), [MacTahoe icon theme](https://github.com/vinceliuice/MacTahoe-icon-theme),
[Inter](https://rsms.me/inter/). The look is inspired by macOS; this project is not affiliated with Apple.
