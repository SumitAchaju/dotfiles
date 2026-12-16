#!/usr/bin/env bash
# Wallpaper picker (SUPER + W): rofi list with thumbnails of the images and videos in ~/Pictures/Wallpapers.
# Images are drawn by hyprpaper (applied through its IPC and saved to hyprpaper.conf).
# Videos and GIFs are live wallpapers played by mpvpaper on a loop with no sound; the choice is saved to
# live-wallpaper, and wallpaper-start.sh brings back whichever one was last picked at login.
# Pressing SUPER + W again closes it.
# Then matugen recolors waybar, rofi, kitty, Hyprland borders and hyprlock to match (~/.config/matugen/config.toml);
# for a video it uses a frame grabbed with ffmpeg.

DIR="$HOME/Pictures/Wallpapers"
CONF="$HOME/.config/hypr/hyprpaper.conf"
LIVE="$HOME/.config/hypr/live-wallpaper"
THEME="$HOME/.config/hypr/menus/script-menu.rasi"
THUMBS="$HOME/.cache/wallpaper-thumbs"

pkill -x rofi && exit 0

mapfile -t walls < <(find -L "$DIR" -maxdepth 1 -type f \
	\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.jxl' \
	-o -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' -o -iname '*.gif' \) | sort)

if [ ${#walls[@]} -eq 0 ]; then
	notify-send -a "Wallpaper" "No wallpapers found" "Add images or videos to $DIR"
	exit 0
fi

is_live() {
	case "${1,,}" in
	*.mp4 | *.webm | *.mkv | *.mov | *.gif) return 0 ;;
	*) return 1 ;;
	esac
}

# Still frame of a video, cached by path and modification time; used as the rofi icon and for matugen
thumb() {
	local key out
	key=$(printf '%s %s' "$1" "$(stat -L -c %Y "$1")" | md5sum | cut -d' ' -f1)
	out="$THUMBS/$key.png"
	if [ ! -s "$out" ]; then
		mkdir -p "$THUMBS"
		# 1s in skips black fade-ins; clips shorter than that fall back to the first frame
		ffmpeg -v error -y -ss 1 -i "$1" -frames:v 1 -vf 'scale=640:-2' "$out" 2>/dev/null
		[ -s "$out" ] || ffmpeg -v error -y -i "$1" -frames:v 1 -vf 'scale=640:-2' "$out" 2>/dev/null
	fi
	printf '%s' "$out"
}

i=$(for f in "${walls[@]}"; do
	name=$(basename "$f")
	if is_live "$f"; then
		printf '%s  (live)\0icon\x1f%s\n' "${name%.*}" "$(thumb "$f")"
	else
		printf '%s\0icon\x1f%s\n' "${name%.*}" "$f"
	fi
done | rofi -dmenu -i -no-custom -format i -show-icons -p Wallpaper -theme "$THEME" \
	-theme-str 'entry { placeholder: "Search wallpapers"; } element-icon { size: 4em; } listview { lines: 6; }') || exit 0
[ -n "$i" ] || exit 0
wall=${walls[$i]}

if is_live "$wall"; then
	command -v mpvpaper >/dev/null || {
		notify-send -a "Wallpaper" "mpvpaper isn't installed" "Install it with: yay -S mpvpaper"
		exit 1
	}
	printf '%s\n' "$wall" >"$LIVE"
	pkill -x mpvpaper
	pkill -x hyprpaper
	"$HOME/.config/hypr/menus/wallpaper-start.sh"
	colors=$(thumb "$wall")
else
	rm -f "$LIVE"
	pkill -x mpvpaper
	# Start hyprpaper if it isn't running (it reads the conf on start, so write it first)
	printf 'splash = false\n\nwallpaper {\n    monitor =\n    path = %s\n    fit_mode = cover\n}\n' "$wall" >"$CONF"
	if ! pgrep -x hyprpaper >/dev/null; then
		setsid -f hyprpaper >/dev/null 2>&1
	else
		for mon in $(hyprctl monitors -j | jq -r '.[].name'); do
			hyprctl hyprpaper wallpaper "$mon, $wall, cover" >/dev/null
		done
	fi
	colors=$wall
fi

# --source-color-index 0 takes the most dominant color instead of asking which one to use
matugen image "$colors" --source-color-index 0 -q || notify-send -a "Wallpaper" "matugen failed" "Colors weren't updated for $(basename "$wall")"
