#!/bin/sh
# Run by swaync for every incoming notification (the "sound" script in config.json).
# Silent while Do Not Disturb is on; critical notifications get a sharper sound.
[ "$(swaync-client -D)" = "true" ] && exit 0
[ -e "$HOME/.cache/swaync-muted" ] && exit 0  # bell button in the notification center

sounds=/usr/share/sounds/freedesktop/stereo
case "$SWAYNC_URGENCY" in
	Critical) sound="$sounds/dialog-warning.oga" ;;
	*) sound="$sounds/message.oga" ;;
esac

pw-play "$sound" >/dev/null 2>&1 &
