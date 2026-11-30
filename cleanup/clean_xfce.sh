#!/usr/bin/env bash
# Remove the XFCE desktop. Keeps ristretto, mousepad and thunar.
set -euo pipefail

# These came in as XFCE dependencies but are still used:
#   polkit-gnome          started by sway for password prompts
#   elementary-icon-theme the icon theme set in gsettings
sudo pacman -D --asexplicit polkit-gnome elementary-icon-theme

mapfile -t PKGS < <(pacman -Qq | grep -E '^(xfce4-|xfwm4|xfdesktop$|xfburn$|parole$|catfish$)' || true)
if [ ${#PKGS[@]} -eq 0 ]; then
    echo "Nothing to remove."
    exit 0
fi

echo "Removing ${#PKGS[@]} XFCE packages:"
printf '  %s\n' "${PKGS[@]}"
echo "(pacman will also drop their unused dependencies and ask before doing anything)"
sudo pacman -Rns "${PKGS[@]}"
