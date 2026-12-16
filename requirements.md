# System Requirements

Everything needed to rebuild this Arch Linux setup from a fresh install.
Snapshot taken 2026-10-04 on an ASUS VivoBook 16 (M1603QA), AMD Ryzen 5 5600H with Radeon Vega graphics, 7.2 GiB RAM.

The full machine-readable lists live in `packages/`. Run `scripts/update-pkglists.sh` to refresh them.

---

## 1. Base system

| Item | Value |
|---|---|
| Bootloader | systemd-boot (UEFI, Secure Boot off) |
| Kernel | `linux` + `linux-firmware`, `amd-ucode` |
| Initramfs | `mkinitcpio` |
| Disk | NVMe: `p1` /boot (vfat), `p2` / (ext4), `p3` /home (ext4) |
| Shell | `zsh` + oh-my-zsh + powerlevel10k |
| Locale / TZ | `en_US.UTF-8`, `Asia/Kathmandu`, keymap `us` |
| User groups | `wheel`, `docker` |

## 2. Packages (pacman, official repos)

Install all at once: `sudo pacman -S --needed - < packages/pkglist-native.txt`

**Base / boot**
`base base-devel linux linux-firmware amd-ucode mkinitcpio efibootmgr sudo zram-generator smartmontools sof-firmware`

**Hyprland desktop**
`hyprland hypridle hyprpaper hyprpicker hyprlauncher hyprshutdown hyprsunset uwsm xdg-desktop-portal-hyprland quickshell awww matugen sddm`

**Bar, launcher, notifications, menus**
`waybar rofi wofi dunst swaync network-manager-applet blueman`

**Screenshots / clipboard / OCR**
`grim slurp cliphist xclip tesseract tesseract-data-eng imagemagick`

**Terminal & CLI tools**
`kitty tmux neovim vim nano git lazygit fzf fd eza jq gum figlet fastfetch btop htop rsync wget unzip inotify-tools`

**Dev toolchains**
`rust python-pip python-pipx uv luarocks make docker docker-buildx docker-compose`

**Audio**
`pipewire pipewire-alsa pipewire-jack pipewire-pulse wireplumber libpulse gst-plugin-pipewire pavucontrol`

**Network / Bluetooth / Firewall**
`networkmanager wpa_supplicant bluez bluez-utils ufw`

**Graphics drivers**
`vulkan-radeon xf86-video-amdgpu xf86-video-ati vulkan-intel intel-media-driver libva-intel-driver vulkan-nouveau xf86-video-nouveau`
(Only the AMD packages are needed on this laptop. The Intel and Nouveau ones were pulled in by the installer.)

**Power / hardware (ASUS)**
`asusctl rog-control-center power-profiles-daemon brightnessctl`

**Theming / Qt / GTK**
`adw-gtk-theme gnome-themes-extra breeze nwg-look nwg-displays qt5-wayland qt6-wayland qt6ct qt6-virtualkeyboard`

**Polkit**
`polkit-gnome polkit-kde-agent`

**Fonts**
`ttf-jetbrains-mono-nerd ttf-firacode-nerd ttf-nerd-fonts-symbols ttf-dejavu ttf-liberation noto-fonts noto-fonts-cjk noto-fonts-emoji otf-font-awesome woff2-font-awesome`

**Apps**
`firefox dolphin nautilus gnome-text-editor loupe vlc tumbler gvfs gvfs-mtp udiskie flatpak tigervnc`

**Printing**
`cups cups-pk-helper system-config-printer`

**Misc**
`pacman-contrib xdg-utils`

## 3. AUR packages (via `yay`)

Install: `grep -v -- '-debug$' packages/pkglist-aur.txt | yay -S --needed -`

| Package | Purpose |
|---|---|
| `yay` | AUR helper |
| `hyprlock-git` | Lock screen (`config/hypr/hyprlock.conf`) |
| `grimblast-git` | Screenshot helper |
| `wlogout` | Power menu (`config/wlogout`) |
| `snappy-switcher` | Alt-tab window switcher |
| `supergfxctl` | ASUS GPU switching |
| `visual-studio-code-bin` | Editor |
| `brave-bin`, `google-chrome` | Browsers |
| `slack-desktop` | Chat |
| `workfolio` | Work app |

## 4. Installed by hand (not tracked by pacman)

These aren't in either package list. On a new machine, install them from these packages:

| Item | Currently at | Package to use |
|---|---|---|
| Kora icon theme | `~/.local/share/icons/kora` | `kora-icon-theme` (AUR) |
| Bibata Modern Classic cursor | `~/.local/share/icons/Bibata-Modern-Classic` | `bibata-cursor-theme-bin` (AUR) |
| Fira Sans (GTK font) | `/usr/share/fonts/Fira_Sans` | `ttf-fira-sans` |
| GeistMono Nerd Font (kitty font) | **not installed** | `otf-geist-mono-nerd` |
| oh-my-zsh | `~/.oh-my-zsh` | `sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"` |
| powerlevel10k | `~/.oh-my-zsh/custom/themes/powerlevel10k` | `git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k` |
| nvm (Node) | `~/.config/nvm` | `curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh \| bash` |

## 5. Services

**System** (`packages/services-system.txt`):
`NetworkManager bluetooth sddm docker ufw power-profiles-daemon cups systemd-timesyncd fstrim.timer`

```bash
sudo systemctl enable --now NetworkManager bluetooth sddm docker ufw power-profiles-daemon cups.socket systemd-timesyncd fstrim.timer
sudo usermod -aG docker $USER
```

**User** (`packages/services-user.txt`): `pipewire.socket pipewire-pulse.socket wireplumber xdg-user-dirs`

---

## 6. Swap

There are two swap devices. zram is fast compressed RAM swap used first. The swapfile is used as overflow and is also where hibernation writes memory.

| Device | Size | Priority | Config |
|---|---|---|---|
| `/dev/zram0` (zstd) | 6 GiB | 100 (used first) | `/etc/systemd/zram-generator.conf` |
| `/swapfile` (ext4 on `/`) | 8 GiB | 10 | `/etc/fstab` |

**zram**: `system/etc/systemd/zram-generator.conf`
```ini
[zram0]
zram-size = 6144
compression-algorithm = zstd
swap-priority = 100
```
```bash
sudo cp system/etc/systemd/zram-generator.conf /etc/systemd/
sudo systemctl daemon-reload && sudo systemctl start systemd-zram-setup@zram0
```

**Swapfile**: the line to add to `/etc/fstab`:
```
/swapfile none swap defaults,pri=10 0 0
```
Create it (8 GiB, which is at least the size of RAM so hibernation fits):
```bash
sudo mkswap -U clear --size 8G --file /swapfile
sudo swapon /swapfile
```

`zswap.enabled=0` is set on the kernel command line, because zswap and zram shouldn't both be active.

## 7. Hibernate

Hibernation writes RAM to `/swapfile`. It needs all four of these:

1. **Swapfile** at least the size of RAM (see above).
2. **Resume hook** in `/etc/mkinitcpio.conf`, placed after `filesystems`:
   ```
   HOOKS=(base udev autodetect microcode modconf kms keyboard keymap consolefont block filesystems resume fsck)
   ```
3. **Kernel parameters** in the systemd-boot entry (`/boot/loader/entries/*.conf`, `options` line):
   ```
   resume=UUID=<root-fs-UUID> resume_offset=<offset> zswap.enabled=0
   ```
   - Root UUID: `findmnt -no UUID /`. On this machine it's `165bae7a-df4d-4306-bd49-2cd141eb3cef`.
   - Offset: `sudo filefrag -v /swapfile | awk '$1=="0:"{print substr($4,1,length($4)-2)}'`. On this machine it's `2684928`.
   - **Both values change** on a new install or whenever the swapfile is recreated.
   - Full current command line: `system/boot/kernel-cmdline.txt`.
4. **Rebuild the initramfs**: `sudo mkinitcpio -P`

`system/setup-hibernate.sh` does steps 1–4 automatically and backs up every file before changing it. On a new machine, edit `ROOT_UUID` at the top of the script first, then:
```bash
sudo bash system/setup-hibernate.sh
reboot
cat /sys/power/resume      # should not be 0:0
systemctl hibernate        # test
```

**Suspend-then-hibernate**: `config/hypr/hypridle.conf` runs `systemctl suspend-then-hibernate` after 30 minutes idle. The delay before hibernating is set in `system/etc/systemd/sleep.conf.d/hibernate.conf` (60 min):
```ini
[Sleep]
AllowSuspendThenHibernate=yes
HibernateDelaySec=60min
```
```bash
sudo install -Dm644 system/etc/systemd/sleep.conf.d/hibernate.conf /etc/systemd/sleep.conf.d/hibernate.conf
```
> This file is **not installed on the current system yet**. Until it is, systemd uses its default and hibernates only when the battery runs low.

## 8. Other system files kept here for reference

| File in repo | System path | Notes |
|---|---|---|
| `system/etc/fstab` | `/etc/fstab` | UUIDs are specific to this machine, so don't copy it as-is |
| `system/etc/mkinitcpio.conf` | `/etc/mkinitcpio.conf` | Includes the `resume` hook |
| `system/etc/locale.conf`, `vconsole.conf` | `/etc/` | `en_US.UTF-8`, `us` keymap |
| `system/boot/kernel-cmdline.txt` | `/proc/cmdline` | Snapshot of the kernel params |

`/etc/pacman.conf` changes: `Color` and `ParallelDownloads = 5` are enabled (set these by hand).
