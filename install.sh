#!/usr/bin/env bash
# Symlink these dotfiles into place. Existing files are moved to a backup dir first.
#   ./install.sh              link config/ -> ~/.config and home/ -> ~
#   ./install.sh --packages   also install packages from packages/ (pacman + yay)
#   ./install.sh --system     also install system files (zram, sleep) and enable services (sudo)
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

link() {
    local src=$1 dst=$2
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        return
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
        mkdir -p "$BACKUP"
        mv "$dst" "$BACKUP/"
        echo "  backed up $dst"
    fi
    ln -s "$src" "$dst"
    echo "  linked $dst"
}

echo "==> Linking ~/.config"
mkdir -p "$HOME/.config"
for f in "$DOTFILES"/config/* ; do
    link "$f" "$HOME/.config/$(basename "$f")"
done

echo "==> Linking home dotfiles"
for f in "$DOTFILES"/home/.[!.]* ; do
    link "$f" "$HOME/$(basename "$f")"
done

if [[ " $* " == *" --packages "* ]]; then
    echo "==> Installing native packages"
    sudo pacman -S --needed - < "$DOTFILES/packages/pkglist-native.txt"
    if ! command -v yay >/dev/null; then
        echo "==> Bootstrapping yay"
        tmp=$(mktemp -d)
        git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
    fi
    echo "==> Installing AUR packages"
    grep -vE -- '-debug$' "$DOTFILES/packages/pkglist-aur.txt" | yay -S --needed -
fi

if [[ " $* " == *" --system "* ]]; then
    echo "==> Installing system files"
    sudo install -Dm644 "$DOTFILES/system/etc/systemd/zram-generator.conf" /etc/systemd/zram-generator.conf
    sudo install -Dm644 "$DOTFILES/system/etc/systemd/sleep.conf.d/hibernate.conf" /etc/systemd/sleep.conf.d/hibernate.conf
    echo "==> Enabling services"
    xargs -a "$DOTFILES/packages/services-system.txt" sudo systemctl enable || true
    xargs -a "$DOTFILES/packages/services-user.txt" systemctl --user enable || true
    sudo usermod -aG docker "$USER"
    echo "Hibernate (swapfile + resume hook + kernel params) is a separate step:"
    echo "  edit ROOT_UUID in system/setup-hibernate.sh, then: sudo bash system/setup-hibernate.sh"
fi

[[ -d "$BACKUP" ]] && echo "Backups saved in $BACKUP"
echo "Done."
