#!/usr/bin/env bash
# Check the i3dots installation for missing packages and broken configs.
set -uo pipefail

DOTS="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
SETTINGS="$CONFIG_DIR/i3dots/settings.sh"

fail=0
warnings=0

section() { printf '\n== %s ==\n' "$1"; }
ok() { printf '  ok    %s\n' "$1"; }
bad() {
	printf '  FAIL  %s\n' "$1"
	fail=$((fail + 1))
}
warn() {
	printf '  WARN  %s\n' "$1"
	warnings=$((warnings + 1))
}
have() { command -v "$1" >/dev/null 2>&1; }

if [[ -r "$SETTINGS" ]]; then
	# shellcheck disable=SC1090
	. "$SETTINGS"
fi

printf 'i3dots doctor\n'

section "Commands"
for cmd in i3 polybar rofi setxkbmap dex; do
	have "$cmd" && ok "$cmd" || bad "$cmd is not installed"
done

if have feh || have xwallpaper; then
	ok "wallpaper setter (feh or xwallpaper)"
else
	bad "install feh or xwallpaper"
fi

if have xfce4-screenshooter || have maim; then
	ok "screenshot tool"
else
	warn "install xfce4-screenshooter, or maim + slop"
fi

term="${TERMINAL:-kitty}"
have "$term" && ok "terminal ($term)" || bad "terminal '$term' is not installed"

for cmd in picom dunst i3lock xss-lock nm-applet; do
	have "$cmd" && ok "$cmd" || warn "$cmd is not installed (optional)"
done

if have pactl || have wpctl; then
	ok "audio control ($(have pactl && echo pactl || echo wpctl))"
else
	warn "install pactl (pulseaudio-utils) or wpctl (PipeWire) for volume controls"
fi

if have python3 && python3 -c 'import PIL' 2>/dev/null; then
	ok "wallpaper previews (Pillow)"
elif have gdk-pixbuf-thumbnailer; then
	ok "wallpaper previews (gdk-pixbuf-thumbnailer)"
else
	warn "no wallpaper preview support (install Python Pillow)"
fi

section "Configs"
for pair in \
	"i3:$CONFIG_DIR/i3/config" \
	"polybar:$CONFIG_DIR/polybar/config.ini" \
	"picom:$CONFIG_DIR/picom/picom.conf" \
	"rofi:$CONFIG_DIR/rofi/config.rasi" \
	"dunst:$CONFIG_DIR/dunst/dunstrc"; do
	name="${pair%%:*}"
	path="${pair#*:}"
	[[ -e "$path" ]] && ok "$name ($path)" || bad "$name config missing: $path"
done

if [[ -r "$CONFIG_DIR/i3/config" ]] && have i3; then
	if i3 -C -c "$CONFIG_DIR/i3/config" >/dev/null 2>&1; then
		ok "i3 config parses"
	else
		bad "i3 config has errors (i3 -C for details)"
	fi
fi

if [[ -r "$CONFIG_DIR/rofi/config.rasi" ]] && have rofi; then
	if rofi -dump-theme -theme "$CONFIG_DIR/rofi/config.rasi" >/dev/null 2>&1; then
		ok "rofi config parses"
	else
		bad "rofi config has errors"
	fi
fi

for path in "$SETTINGS" "$CONFIG_DIR/i3/local.conf"; do
	[[ -e "$path" ]] && ok "$path" || warn "$path missing (run ./setup.sh)"
done

if [[ -r "$CONFIG_DIR/polybar/theme.ini" ]]; then
	ok "active theme ($(awk -F' *= *' '$1 == "background" { print $2; exit }' "$CONFIG_DIR/polybar/theme.ini"))"
else
	bad "polybar/theme.ini is missing"
fi

section "Wallpapers"
wall="${WALLPAPER_DIR:-$HOME/Pictures/wall}"
if [[ -d "$wall" ]]; then
	count=$(find "$wall" -maxdepth 2 -type f \
		\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
		-o -iname '*.webp' -o -iname '*.bmp' \) 2>/dev/null | wc -l)
	if ((count > 0)); then
		ok "$wall ($count image(s))"
	else
		warn "$wall has no images"
	fi
else
	warn "$wall does not exist (run ./install.sh)"
fi

if [[ -n "${DISPLAY:-}" ]]; then
	section "Running"
	for proc in polybar picom dunst; do
		if pgrep -x "$proc" >/dev/null 2>&1; then
			ok "$proc is running"
		else
			warn "$proc is not running"
		fi
	done
fi

printf '\n%d failure(s), %d warning(s)\n' "$fail" "$warnings"
((fail == 0)) || exit 1
