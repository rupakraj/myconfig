#!/usr/bin/env bash
# Set up these dotfiles on a fresh Arch machine.
#   ./install.sh         install packages, link configs, set up tmux and zsh plugins
#   ./install.sh links   only link configs
#   ./install.sh tlp     only link TLP battery settings
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

# repo path -> where it goes
LINKS=(
    "alacritty:$CONFIG/alacritty"
    "emacs:$CONFIG/emacs"
    "kanshi:$CONFIG/kanshi"
    "nvim:$CONFIG/nvim"
    "rofi:$CONFIG/rofi"
    "sway:$CONFIG/sway"
    "swaync:$CONFIG/swaync"
    "waybar:$CONFIG/waybar"
    "tmux/tmux.conf:$HOME/.tmux.conf"
    "zsh/zshrc:$HOME/.zshrc"
)

install_packages() {
    echo "==> Installing packages"
    grep -vE '^\s*(#|$)' "$REPO/packages.txt" | sudo pacman -S --needed -
}

link_configs() {
    echo "==> Linking configs"
    mkdir -p "$CONFIG"
    for entry in "${LINKS[@]}"; do
        src="$REPO/${entry%%:*}"
        dest="${entry#*:}"

        if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
            echo "    ok      $dest"
            continue
        fi
        # keep whatever was there before
        if [ -e "$dest" ] || [ -L "$dest" ]; then
            mv "$dest" "$dest.bak.$(date +%Y%m%d%H%M%S)"
            echo "    backup  $dest"
        fi
        ln -s "$src" "$dest"
        echo "    linked  $dest"
    done
}

setup_tmux() {
    echo "==> Setting up tmux plugins"
    if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
        git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
    fi
    "$HOME/.tmux/plugins/tpm/bin/install_plugins" || true
}

setup_zsh() {
    echo "==> Setting up oh-my-zsh"
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh "$HOME/.oh-my-zsh"
    fi
    local plugin="$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
    if [ ! -d "$plugin" ]; then
        git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$plugin"
    fi
}

setup_tlp() {
    echo "==> Linking TLP drop-ins"
    for f in "$REPO"/tlp/*.conf; do
        sudo ln -sf "$f" "/etc/tlp.d/$(basename "$f")"
        echo "    linked  /etc/tlp.d/$(basename "$f")"
    done
    sudo tlp start >/dev/null
}

case "${1:-all}" in
    links) link_configs ;;
    tlp)   setup_tlp ;;
    all)   install_packages; link_configs; setup_tmux; setup_zsh; setup_tlp ;;
    *)     echo "usage: $0 [links|tlp]"; exit 1 ;;
esac

echo "==> Done. Log out and pick Sway at login."
