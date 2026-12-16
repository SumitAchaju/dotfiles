# dotfiles

Arch Linux + Hyprland setup. Packages, swap, and hibernate details are in [requirements.md](requirements.md).

## Layout

```
dotfiles/
├── config/                 → symlinked into ~/.config/
│   ├── hypr/               Hyprland (Lua config), hypridle, hyprlock, scripts, menus, OSD, battery warning
│   ├── waybar/             bar config, style.css, popup/menu scripts
│   ├── swaync/             notification center + toasts (opens bottom-right), notification sound
│   ├── matugen/            wallpaper → color templates for waybar, rofi, kitty, hypr, hyprlock, swaync
│   ├── rofi/               config.rasi, color schemes, launcher styles
│   ├── nvim/               LazyVim-based Neovim config (git submodule, its own repo)
│   ├── kitty/  wlogout/  btop/  snappy-switcher/  rog/  autostart/
│   ├── gtk-3.0/  gtk-4.0/  nwg-look/  xsettingsd/     GTK theming
│   └── mimeapps.list  user-dirs.dirs  user-dirs.locale
├── home/                   → symlinked into ~/
│   └── .zshrc  .p10k.zsh  .tmux.conf  .gitconfig
├── system/                 root-owned files (copied, never symlinked)
│   ├── etc/systemd/zram-generator.conf
│   ├── etc/systemd/sleep.conf.d/hibernate.conf
│   ├── etc/mkinitcpio.conf  etc/fstab  etc/locale.conf  etc/vconsole.conf
│   ├── boot/kernel-cmdline.txt
│   └── setup-hibernate.sh
├── packages/               pkglist-native.txt, pkglist-aur.txt, services-*.txt
├── scripts/update-pkglists.sh
├── install.sh
├── .gitignore
└── requirements.md
```

## Install on a new machine

```bash
git clone --recurse-submodules <this-repo> ~/dotfiles && cd ~/dotfiles
./install.sh --packages --system     # packages, symlinks, zram/sleep config, services
sudo bash system/setup-hibernate.sh  # after editing ROOT_UUID in it
```

`./install.sh` with no flags only creates the symlinks. If a file already exists where a link would go, it's moved to `~/.dotfiles-backup-<date>/` first.

## How the linking works

`install.sh` replaces each folder in `config/` and each file in `home/` with a symlink:

```
~/.config/waybar  →  ~/dotfiles/config/waybar
~/.zshrc          →  ~/dotfiles/home/.zshrc
```

There is only one real copy of every file, and it lives in this repo. Editing `~/.config/waybar/style.css` edits `~/dotfiles/config/waybar/style.css`, and the other way round. Apps don't notice the difference.

Check that everything is linked:
```bash
ls -l ~/.config | grep dotfiles
```

Only whole folders are linked, so anything an app writes inside them lands in the repo too. Caches, `backup-*` folders, and local-only files are kept out of git by `.gitignore`.

## Keeping it up to date

Edits are already in the repo, so just review and commit:
```bash
cd ~/dotfiles
git status && git diff
git add -A && git commit -m "waybar: ..."
```

To track a new app's config, move it in and re-run the installer (it only links what isn't linked yet):
```bash
mv ~/.config/<app> ~/dotfiles/config/
./install.sh
```

To undo a bad change: `git checkout -- <file>` (or `git log` and `git revert`).

### Wallpaper colors (matugen)

`SUPER+W` picks a wallpaper and runs matugen, which rewrites these files from `config/matugen/templates/`:
`waybar/colors.css`, `swaync/colors.css`, `rofi/colors/matugen.rasi`, `kitty/colors-matugen.conf`, `hypr/colors.lua`, `hypr/hyprlock-colors.conf`.
They are committed so a fresh clone works before matugen has ever run. They change on every wallpaper switch: commit them, or drop the change with `git checkout -- '*colors*'`.

### Neovim (submodule)

`config/nvim` is its own repo ([NeovimConfig](https://github.com/SumitAchaju/NeovimConfig)). Commit and push Neovim changes from inside it, then record the new version here:
```bash
cd ~/dotfiles/config/nvim && git commit -am "..." && git push
cd ~/dotfiles && git add config/nvim && git commit -m "nvim: bump"
```

Refresh the package lists, enabled services, and `/etc` snapshots with:
```bash
./scripts/update-pkglists.sh && git diff
```
