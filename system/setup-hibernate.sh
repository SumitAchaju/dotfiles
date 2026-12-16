#!/usr/bin/env bash
# Set up hibernation to /swapfile on Arch (ext4 root, systemd-boot, mkinitcpio).
# Run with: sudo bash setup-hibernate.sh
set -euo pipefail

SWAPFILE=/swapfile
SWAPSIZE=8G
ROOT_UUID=165bae7a-df4d-4306-bd49-2cd141eb3cef
MKINIT=/etc/mkinitcpio.conf
ENTRIES_DIR=/boot/loader/entries
UKI_DIR=/boot/EFI/Linux
KCMDLINE=/etc/kernel/cmdline
BACKUP_DIR=/root/hibernate-backup-$(date +%Y%m%d-%H%M%S)

die() { echo "ERROR: $*" >&2; exit 1; }
step() { echo; echo "==> $*"; }

[[ $EUID -eq 0 ]] || die "run as root: sudo bash $0"

# ---------- Preflight (no changes yet) ----------
step "Preflight checks"

[[ "$(findmnt -no UUID /)" == "$ROOT_UUID" ]] || die "root UUID does not match $ROOT_UUID"
[[ "$(findmnt -no FSTYPE -T "$SWAPFILE")" == ext4 ]] || die "$SWAPFILE is not on ext4"

avail_kb=$(df --output=avail -k / | tail -1)
(( avail_kb > 10 * 1024 * 1024 )) || die "need at least 10G free on /"

if swapon --show=NAME,USED --bytes --noheadings | awk -v f="$SWAPFILE" '$1==f && $2>0' | grep -q .; then
    die "$SWAPFILE is currently in use; free some memory and retry"
fi

grep -qE '^HOOKS=' "$MKINIT" || die "no HOOKS= line in $MKINIT"

# Decide where the kernel command line lives
USE_ENTRIES=0; USE_UKI=0
shopt -s nullglob
entries=("$ENTRIES_DIR"/*.conf)
ukis=("$UKI_DIR"/*.efi)
shopt -u nullglob
(( ${#entries[@]} > 0 )) && USE_ENTRIES=1
(( ${#ukis[@]} > 0 )) && USE_UKI=1
(( USE_ENTRIES || USE_UKI )) || die "found neither $ENTRIES_DIR/*.conf nor $UKI_DIR/*.efi"

echo "Boot entries: ${entries[*]:-none}"
echo "UKIs:         ${ukis[*]:-none}"
echo "All checks passed."

# ---------- Backups ----------
step "Backing up config to $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
cp -a "$MKINIT" "$BACKUP_DIR/"
(( USE_ENTRIES )) && cp -a "${entries[@]}" "$BACKUP_DIR/"
[[ -f "$KCMDLINE" ]] && cp -a "$KCMDLINE" "$BACKUP_DIR/"
cp -a /etc/fstab "$BACKUP_DIR/"

# ---------- 1. Swapfile ----------
step "Recreating $SWAPFILE at $SWAPSIZE"
swapoff "$SWAPFILE" 2>/dev/null || true
rm -f "$SWAPFILE"
mkswap -U clear --size "$SWAPSIZE" --file "$SWAPFILE"
swapon "$SWAPFILE"
swapon --show

# ---------- 2. Resume offset ----------
step "Computing resume offset"
OFFSET=$(filefrag -v "$SWAPFILE" | awk '$1=="0:"{gsub(/\./,"",$4); print $4; exit}')
[[ "$OFFSET" =~ ^[0-9]+$ ]] || die "could not determine resume offset (got '$OFFSET')"
echo "resume_offset=$OFFSET"
PARAMS="resume=UUID=$ROOT_UUID resume_offset=$OFFSET"

# Remove any old resume params from a string, then append new ones
add_params() {
    sed -E 's/[[:space:]]+resume(_offset)?=[^[:space:]]*//g; s/[[:space:]]+$//' <<<"$1" | sed "s|\$| $PARAMS|"
}

# ---------- 3. mkinitcpio resume hook ----------
step "Adding resume hook to $MKINIT"
if grep -E '^HOOKS=' "$MKINIT" | grep -qw resume; then
    echo "resume hook already present"
elif grep -E '^HOOKS=' "$MKINIT" | grep -qw filesystems; then
    sed -i -E '/^HOOKS=/ s/\bfilesystems\b/filesystems resume/' "$MKINIT"
else
    die "HOOKS line has no 'filesystems' hook; edit manually"
fi
grep -E '^HOOKS=' "$MKINIT"

# ---------- 4. Kernel parameters ----------
if (( USE_ENTRIES )); then
    for e in "${entries[@]}"; do
        step "Updating options in $e"
        grep -qE '^options' "$e" || { echo "  (no options line, skipping)"; continue; }
        tmp=$(mktemp)
        while IFS= read -r line || [[ -n "$line" ]]; do
            if [[ "$line" =~ ^options ]]; then add_params "$line"; else printf '%s\n' "$line"; fi
        done <"$e" >"$tmp"
        cat "$tmp" >"$e"; rm -f "$tmp"
        grep -E '^options' "$e"
    done
fi

if (( USE_UKI )); then
    step "Updating $KCMDLINE (UKI)"
    if [[ ! -f "$KCMDLINE" ]]; then
        # Seed from the running cmdline, dropping loader-specific bits
        sed -E 's/(^| )(BOOT_IMAGE|initrd)=[^ ]*//g' /proc/cmdline >"$KCMDLINE"
    fi
    add_params "$(head -1 "$KCMDLINE")" >"$KCMDLINE.new"
    mv "$KCMDLINE.new" "$KCMDLINE"
    cat "$KCMDLINE"
fi

# ---------- 5. Rebuild initramfs ----------
step "Rebuilding initramfs (mkinitcpio -P)"
mkinitcpio -P

step "Done"
cat <<EOF
Backups:        $BACKUP_DIR
Kernel params:  $PARAMS

Next:
  1. reboot
  2. check:  cat /proc/cmdline   (should contain resume=...)
             cat /sys/power/resume   (should not be 0:0)
  3. save your work, then test:  systemctl hibernate

If it fails to boot: press 'e' on the systemd-boot entry, delete the
resume=... resume_offset=... params, boot, and restore files from $BACKUP_DIR.
EOF
