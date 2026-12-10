#!/bin/sh
# Open the Flameshot editor on the focused monitor, skipping the monitor picker
# (Flameshot cannot detect the active monitor itself on Wayland).
n=$(swaymsg -t get_outputs -r | jq 'map(select(.active)) | map(.focused) | index(true)')
exec flameshot screen --number "$n" --edit
