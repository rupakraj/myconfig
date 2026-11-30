# Sway config

My everyday [Sway](https://swaywm.org) setup: a laptop that docks to an external monitor, with
[waybar](../waybar) on top, [swaync](../swaync) for notifications, and the same Catppuccin colors throughout.

## Setup

```sh
ln -s /workspace/myconfigs/sway   ~/.config/sway
ln -s /workspace/myconfigs/waybar ~/.config/waybar
ln -s /workspace/myconfigs/swaync ~/.config/swaync
```

Programs it expects:

```
waybar swaync swayidle swaylock kanshi rofi alacritty foot nemo
wiremix wireplumber playerctl brightnessctl grim slurp swappy
network-manager-applet polkit-gnome jq ttf-jetbrains-mono-nerd
```

Reload with `Super+Shift+c` after editing.

## Keys

`Super` is the main modifier. Vim keys (`h j k l`) and arrow keys both work for movement.

| Keys                      | Action                               |
| ------------------------- | ------------------------------------ |
| `Super+Return`            | Terminal (alacritty)                 |
| `Super+/`                 | App launcher (rofi)                  |
| `Super+e`                 | File manager (nemo)                  |
| `Super+w`                 | Close window                         |
| `Super+h/j/k/l`           | Move focus                           |
| `Super+Shift+h/j/k/l`     | Move window                          |
| `Super+1…0`               | Go to workspace                      |
| `Super+Shift+1…0`         | Send window to workspace             |
| `Super+f`                 | Fullscreen                           |
| `Super+Shift+space`       | Toggle floating                      |
| `Super+b` / `Super+v`     | Split horizontal / vertical          |
| `Super+s` / `t` / `x`     | Stacking / tabbed / toggle split     |
| `Super+a`                 | Focus parent container               |
| `Super+r`                 | Resize mode (`Esc` to leave)         |
| `Super+-`                 | Show scratchpad                      |
| `Super+Shift+-`           | Send window to scratchpad            |
| `Super+n`                 | Notification center                  |
| `Super+space`             | Switch keyboard layout (us ⇄ np)     |
| `Super+Ctrl+l`            | Lock screen                          |
| `Super+Shift+p` / `o`     | Primary display: external / laptop   |
| `Print`                   | Screenshot a region (edit in swappy) |
| `Super+Shift+c`           | Reload config                        |
| `Super+Shift+e`           | Exit sway                            |

Media, volume and brightness keys work too, even on the lock screen. Volume stops at 100%.

## Good to know

- **Monitors** are handled by [kanshi](../kanshi): plug in a screen and the layout switches by itself.
  `set_primary.sh` puts workspaces 1–4 on the primary screen and 5–8 on the other one.
- **Idle**: the screen locks after 5 minutes and turns off after 10. It also locks before suspend.
- **Sound**: click the volume in waybar to open `wiremix`, right-click it to mute.
- **Notifications**: click the bell in waybar to open the notification center, right-click it for Do Not Disturb.
