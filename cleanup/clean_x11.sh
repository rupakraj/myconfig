#!/usr/bin/env bash
# Remove leftovers from the old X11 / i3 / qtile setup.
# Sway (Wayland) does not use any of these.
set -euo pipefail

PKGS=(
    polybar picom nitrogen lxappearance lxsession cbatticon
    betterlockscreen i3lock-color rofi-power-menu
    xorg-xkill xf86-video-fbdev xf86-video-vesa xf86-input-wacom
    netctl wireless_tools python-iwlib
)

# skip anything that is already gone
mapfile -t INSTALLED < <(pacman -Qq "${PKGS[@]}" 2>/dev/null || true)
if [ ${#INSTALLED[@]} -eq 0 ]; then
    echo "Nothing to remove."
    exit 0
fi

echo "Removing: ${INSTALLED[*]}"
echo "(pacman will also drop their unused dependencies and ask before doing anything)"
sudo pacman -Rns "${INSTALLED[@]}"
