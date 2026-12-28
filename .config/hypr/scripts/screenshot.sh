#!/usr/bin/env bash
# screenshot.sh region|window|output copy|save
set -euo pipefail

# the card: a click on it opens the shot
card() { # card <file> <timeout-ms> <body>
	if [[ "$(notify-send -e -a osd -u low -t "$2" -i "$1" -A default=Open Screenshot "$3")" == default ]]; then
		exec xdg-open "$1"
	fi
}

# one capture at a time: a press while one runs does nothing. Held to the
# grab only (wl-copy stays on to serve the clipboard), never the card.
exec 9>"$XDG_RUNTIME_DIR/hypr-screenshot.lock"
flock -n 9 || exit 0

# the target comes first: a cancelled selection leaves the clipboard alone
flag=-g
case "$1" in
	region) target=$(slurp) ;;
	window) target=$(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"') ;;
	output)
		flag=-o
		target=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
		;;
esac

if [[ "$2" == save ]]; then
	dir=~/pic/screenshots
	mkdir -p "$dir"
	file="$dir/$(date +%F_%H-%M-%S_%N).png"
	grim "$flag" "$target" "$file"
	flock -u 9
	card "$file" 3000 "saved: ${file/#$HOME/\~}"
else
	# the card's preview: a runtime file per grab, aged out
	dir="$XDG_RUNTIME_DIR/hypr-screenshots"
	install -d -m 700 "$dir"
	find "$dir" -type f -mmin +10 -delete
	file=$(mktemp "$dir/XXXXXX.png")
	grim "$flag" "$target" "$file"
	flock -u 9
	wl-copy -t image/png <"$file"
	card "$file" 2000 "$1 copied to clipboard"
fi
