#!/bin/sh
# Usage: sudo sh install.sh   (applies after the next reboot)
set -eu
[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
install -Dm644 "$(dirname "$0")/50-dotfiles-critical.conf" /etc/UPower/UPower.conf.d/50-dotfiles-critical.conf
echo "Installed. Reboot to apply."
