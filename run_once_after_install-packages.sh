#!/usr/bin/env bash
# Installs the packages listed in ~/.config/packages. Safe to re-run (--needed).
# chezmoi runs this once per machine; delete the state to run again: chezmoi state delete-bucket --bucket=scriptState
set -u

PKG_DIR="$HOME/.config/packages"
strip() { sed "s/#.*//" "$1" | awk 'NF {print $1}'; }

if ! command -v pacman >/dev/null; then
    echo "dotfiles: not an Arch system, skipping package install"
    exit 0
fi

if [ -f "$PKG_DIR/pacman.txt" ]; then
    echo "dotfiles: installing repo packages (sudo needed)"
    strip "$PKG_DIR/pacman.txt" | sudo pacman -S --needed --noconfirm - \
        || echo "dotfiles: pacman failed, rerun by hand: sed \"s/#.*//\" $PKG_DIR/pacman.txt | sudo pacman -S --needed -"
fi

if [ -f "$PKG_DIR/aur.txt" ]; then
    helper=$(command -v yay || command -v paru || true)
    list=$(strip "$PKG_DIR/aur.txt")
    if [ -n "$helper" ]; then
        echo "dotfiles: installing AUR packages with $(basename "$helper")"
        printf '%s\n' "$list" | "$helper" -S --needed - \
            || echo "dotfiles: AUR install failed, rerun by hand"
    else
        echo "dotfiles: no AUR helper (yay/paru). Install yay first, then these:"
        printf '  %s\n' $list
    fi
fi
