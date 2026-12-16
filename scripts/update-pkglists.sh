#!/usr/bin/env bash
# Refresh package lists, enabled services and system file snapshots from the running system.
set -euo pipefail
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

pacman -Qqen > "$DOTFILES/packages/pkglist-native.txt"
pacman -Qqem > "$DOTFILES/packages/pkglist-aur.txt"
systemctl list-unit-files --state=enabled --no-legend | awk '{print $1}' > "$DOTFILES/packages/services-system.txt"
systemctl --user list-unit-files --state=enabled --no-legend | awk '{print $1}' > "$DOTFILES/packages/services-user.txt"

cp /etc/systemd/zram-generator.conf "$DOTFILES/system/etc/systemd/"
cp /etc/mkinitcpio.conf /etc/fstab /etc/locale.conf /etc/vconsole.conf "$DOTFILES/system/etc/"
[[ -f /etc/systemd/sleep.conf.d/hibernate.conf ]] && cp /etc/systemd/sleep.conf.d/hibernate.conf "$DOTFILES/system/etc/systemd/sleep.conf.d/"
cat /proc/cmdline > "$DOTFILES/system/boot/kernel-cmdline.txt"

echo "Updated. Review with: git -C $DOTFILES diff"
