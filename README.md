# dotfiles

Arch Linux + Hyprland (Lua config) desktop, managed with [chezmoi](https://www.chezmoi.io/).
Wallpaper-driven colors: `wallpaper` runs matugen, which themes Hyprland, kitty and Vicinae.

![screenshot](docs/screenshot.png)
<!-- TODO: add a screenshot at docs/screenshot.png -->

## Install

```sh
chezmoi init --apply KamalSDhami
```

This applies the configs and runs a one-time script that installs everything in
`~/.config/packages/pacman.txt` (sudo needed) and `aur.txt` (needs yay or paru, else it prints the list).
Wallpapers are not in this repo: put images in `~/Pictures/Wallpapers`, then run `wallpaper random`.
Without images, `wallpaper restore` at login just skips.

## Layout

```
dot_config/hypr/        Hyprland: hyprland.lua + conf/*.lua (vars, input, look, keybinds, ...)
dot_config/matugen/     matugen config + templates (hypr, kitty, vicinae)
dot_config/kitty/       kitty.conf (colors.conf is generated)
dot_config/vicinae/     launcher settings
dot_config/packages/    pacman.txt, aur.txt, removed.txt
dot_local/bin/          wallpaper, powermenu
dot_local/share/        capy.desktop + icons
run_once_after_install-packages.sh
.chezmoiignore          generated files, caches, backups, wallpapers
```

Generated and not committed: `~/.config/hypr/generated/colors.lua`, `~/.config/kitty/colors.conf`, Vicinae theme.

## Keybinds (SUPER = Windows key)

| Keys | Action |
|---|---|
| SUPER + Return | terminal (kitty) |
| SUPER + E | file manager (dolphin) |
| SUPER + Space | launcher (Vicinae) |
| SUPER + V | clipboard history |
| SUPER + W | pick wallpaper |
| SUPER + SHIFT + W | random wallpaper |
| SUPER + SHIFT + E | power menu |
| SUPER + Q | close window |
| SUPER + F | fullscreen |
| SUPER + SHIFT + F | toggle floating |
| SUPER + P | pseudo-tile |
| SUPER + J | toggle split direction |
| SUPER + arrows | focus |
| SUPER + SHIFT + arrows | move window |
| SUPER + CTRL + arrows | resize window |
| SUPER + LMB / RMB drag | move / resize window |
| SUPER + 1..0 | go to workspace |
| SUPER + SHIFT + 1..0 | move window to workspace |
| SUPER + scroll | next/previous workspace |
| SUPER + S / SHIFT + S | scratchpad toggle / send window |
| Volume, mic, brightness, media keys | wpctl, brightnessctl, playerctl |
