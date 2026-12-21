# SDDM login screen (macos theme)

System files cannot live in chezmoi's home tree, so they are kept here and installed by script.
`.chezmoiignore` skips this folder.

- `macos/`: the QML theme (Qt6, SDDM 0.21+). Copied to `/usr/share/sddm/themes/macos`.
- `10-theme.conf`: copied to `/etc/sddm.conf.d/10-theme.conf`. Selects the theme.
- `install.sh`: run `sudo ~/.local/share/chezmoi/system/sddm/install.sh`. Also creates
  `/var/lib/sddm-wallpaper` (owned by the user). `wallpaper set` and `wallpaper sddm` write
  `current.jpg` there, and the theme reads it.

Test without touching the live session (never restart sddm):

    sddm-greeter-qt6 --test-mode --theme ~/.local/share/chezmoi/system/sddm/macos
