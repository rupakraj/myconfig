# myconfigs

My dotfiles for an Arch Linux laptop running Sway.

| Folder      | What                                     |
| ----------- | ---------------------------------------- |
| `sway`      | Window manager ([notes](sway/README.md)) |
| `waybar`    | Top bar                                  |
| `swaync`    | Notifications                            |
| `kanshi`    | Monitor layouts                          |
| `rofi`      | App launcher                             |
| `alacritty` | Terminal                                 |
| `tmux`      | Terminal multiplexer                     |
| `nvim`      | Neovim (not active)                      |
| `emacs`     | Emacs                                    |

## New laptop

```sh
git clone <this repo> ~/myconfigs
cd ~/myconfigs
./install.sh
```

That installs everything in `packages.txt`, links each config into `~/.config`
and sets up the tmux plugins. If a config is already there, it gets moved to
`*.bak.<date>` first, so nothing is lost.

Already have the packages? `./install.sh links` only does the linking.

## After installing

A few things the script can't do for you:

- Copy your wallpapers to `~/wallpapers/` (sway expects `plant.jpg`).
- Check the monitor names in `kanshi/config` (`swaymsg -t get_outputs`).
- Sign in to Google for the calendar, once:
  `XDG_CURRENT_DESKTOP=GNOME gnome-control-center online-accounts`
  (needs `gnome-control-center`, you can remove it afterwards).
- Open nvim and emacs once so they download their plugins.

## Adding a new config

Put the folder here, add a line to `LINKS` in `install.sh`, and add any
new packages to `packages.txt`.

## Cleanup

`cleanup/` has scripts to strip old desktops off a machine that had them:

- `clean_x11.sh` removes the old X11 / i3 / qtile tools
- `clean_xfce.sh` removes XFCE but keeps thunar, mousepad and ristretto

Both only touch what's installed, and pacman asks before removing anything.
