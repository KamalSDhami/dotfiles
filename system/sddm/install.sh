#!/usr/bin/env bash
# Install the macos SDDM theme. Run once, and again after editing the theme:
#   sudo ~/.local/share/chezmoi/system/sddm/install.sh
# Never restarts sddm. The new theme shows at the next logout or reboot.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
owner=${SUDO_USER:-kamal}
stamp=$(date +%F)
theme=/usr/share/sddm/themes/macos
conf=/etc/sddm.conf.d/10-theme.conf
wall=/var/lib/sddm-wallpaper

if [ -e "$theme" ]; then
    rm -rf "$theme.bak-$stamp"
    mv "$theme" "$theme.bak-$stamp"
fi
install -d -m 755 "$theme"
cp -r "$here/macos/." "$theme/"
find "$theme" -type d -exec chmod 755 {} +
find "$theme" -type f -exec chmod 644 {} +

install -d -m 755 /etc/sddm.conf.d
[ -e "$conf" ] && cp -p "$conf" "$conf.bak-$stamp"
install -m 644 "$here/10-theme.conf" "$conf"

# Wallpaper drop box: owned by the user so ~/.local/bin/wallpaper can write it without sudo.
install -d -m 755 -o "$owner" -g "$(id -gn "$owner")" "$wall"

echo "theme:  $theme"
echo "config: $conf"
echo "wallpaper dir: $wall (owner $owner)"
echo "next: wallpaper sddm"
