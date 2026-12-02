#!/usr/bin/env bash
# Generate per-user overrides for the i3 dots.
#
#   ./setup.sh                 interactive wizard
#   ./setup.sh --yes           accept the current values (no prompts)
#   ./setup.sh --layout us,ru --mod super --terminal foot
#
# Values are stored outside the repo so updates never overwrite them:
#   ~/.config/i3dots/settings.sh   (scripts)
#   ~/.config/i3/local.conf        (modifier, terminal)
#   ~/.config/rofi-local.rasi      (rofi terminal)
set -euo pipefail

DOTS="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
SETTINGS="$CONFIG_DIR/i3dots/settings.sh"
LOCAL_CONF="$CONFIG_DIR/i3/local.conf"
ROFI_LOCAL="$CONFIG_DIR/rofi-local.rasi"

ASSUME=0
opt_layout=""
opt_kb=""
opt_mod=""
opt_term=""
opt_height=""
opt_font=""
opt_wall=""
opt_theme=""
opt_battery="__unset__"

usage() {
	cat <<EOF
Usage: ./setup.sh [option]

Without options this runs an interactive wizard. Press Enter to keep the
value shown in brackets.

Options:
  --layout LAYOUT       keyboard layout(s), e.g. us or us,ru
  --kb-option OPTION    setxkbmap option, e.g. grp:win_space_toggle,
                        or "none" to disable
  --mod ALT|SUPER       i3 modifier key (default: Alt)
  --terminal NAME       terminal to launch (kitty, foot, alacritty, xterm)
  --bar-height PX       polybar height (default: 26)
  --bar-font SIZE       polybar font size (default: 9)
  --wallpaper-dir DIR   wallpaper folder (default: ~/Pictures/wall)
  --theme NAME          default theme (default: gray)
  --battery             always show the battery module
  --no-battery          never show the battery module
  -y, --yes             use current values, do not prompt
  -h, --help            show this help
EOF
}

while [[ $# -gt 0 ]]; do
	case "$1" in
		--layout)
			(( $# >= 2 )) || { echo "--layout needs a value" >&2; exit 1; }
			opt_layout="$2"
			shift
			;;
		--kb-option)
			(( $# >= 2 )) || { echo "--kb-option needs a value" >&2; exit 1; }
			case "$2" in
				"" | none | off) opt_kb="__none__" ;;
				*) opt_kb="$2" ;;
			esac
			shift
			;;
		--mod)
			(( $# >= 2 )) || { echo "--mod needs a value" >&2; exit 1; }
			opt_mod="$2"
			shift
			;;
		--terminal)
			(( $# >= 2 )) || { echo "--terminal needs a value" >&2; exit 1; }
			opt_term="$2"
			shift
			;;
		--bar-height)
			(( $# >= 2 )) || { echo "--bar-height needs a value" >&2; exit 1; }
			opt_height="$2"
			shift
			;;
		--bar-font)
			(( $# >= 2 )) || { echo "--bar-font needs a value" >&2; exit 1; }
			opt_font="$2"
			shift
			;;
		--wallpaper-dir)
			(( $# >= 2 )) || { echo "--wallpaper-dir needs a value" >&2; exit 1; }
			opt_wall="$2"
			shift
			;;
		--theme)
			(( $# >= 2 )) || { echo "--theme needs a value" >&2; exit 1; }
			opt_theme="$2"
			shift
			;;
		--battery) opt_battery="battery" ;;
		--no-battery) opt_battery="" ;;
		-y | --yes) ASSUME=1 ;;
		-h | --help) usage; exit 0 ;;
		*) echo "unknown option: $1" >&2; usage >&2; exit 1 ;;
	esac
	shift
done

detect_terminal() {
	local t
	for t in kitty foot alacritty xterm; do
		if command -v "$t" >/dev/null 2>&1; then
			printf '%s' "$t"
			return 0
		fi
	done
	printf 'kitty'
}

has_battery() {
	local b
	for b in /sys/class/power_supply/*; do
		[[ -r "$b/type" ]] || continue
		[[ "$(cat "$b/type" 2>/dev/null)" == "Battery" ]] && return 0
	done
	return 1
}

detect_theme() {
	local theme_file="$CONFIG_DIR/polybar/theme.ini"
	local f
	if [[ -r "$theme_file" ]]; then
		for f in "$CONFIG_DIR"/polybar/themes/*.ini; do
			[[ -f "$f" ]] || continue
			if cmp -s "$theme_file" "$f"; then
				basename "$f" .ini
				return 0
			fi
		done
	fi
	printf 'gray'
}

# Existing values are the defaults, so re-running the wizard is safe.
if [[ -r "$SETTINGS" ]]; then
	# shellcheck disable=SC1090
	. "$SETTINGS"
fi

LAYOUT="${KBD_LAYOUT:-us}"
KB_OPTIONS="${KBD_OPTIONS-grp:win_space_toggle}"
MOD="${MODIFIER:-Alt}"
TERM_CMD="${TERMINAL:-$(detect_terminal)}"
HEIGHT="${BAR_HEIGHT:-26}"
FONT="${BAR_FONT:-9}"
WALL="${WALLPAPER_DIR:-$HOME/Pictures/wall}"
THEME="${DEFAULT_THEME:-$(detect_theme)}"

if [[ -v BAR_BATTERY ]]; then
	BATTERY="$BAR_BATTERY"
elif has_battery; then
	BATTERY="battery"
else
	BATTERY=""
fi

# Command-line flags win over stored values.
[[ -n "$opt_layout" ]] && LAYOUT="$opt_layout"
if [[ -n "$opt_kb" ]]; then
	if [[ "$opt_kb" == "__none__" ]]; then
		KB_OPTIONS=""
	else
		KB_OPTIONS="$opt_kb"
	fi
fi
[[ -n "$opt_mod" ]] && MOD="$opt_mod"
[[ -n "$opt_term" ]] && TERM_CMD="$opt_term"
[[ -n "$opt_height" ]] && HEIGHT="$opt_height"
[[ -n "$opt_font" ]] && FONT="$opt_font"
[[ -n "$opt_wall" ]] && WALL="$opt_wall"
[[ -n "$opt_theme" ]] && THEME="$opt_theme"
[[ "$opt_battery" != "__unset__" ]] && BATTERY="$opt_battery"

ask() {
	local prompt="$1" default="$2" answer
	if ((ASSUME)) || [[ ! -t 0 ]]; then
		printf '%s' "$default"
		return 0
	fi
	read -r -p "$prompt [$default]: " answer || answer=""
	printf '%s' "${answer:-$default}"
}

if ((!ASSUME)) && [[ -t 0 ]]; then
	echo "==> i3dots setup"
	echo "    Press Enter to keep the current value."
	echo

	LAYOUT=$(ask "Keyboard layout(s)" "$LAYOUT")
	KB_OPTIONS=$(ask "Layout switch option (or none)" "${KB_OPTIONS:-none}")
	case "$KB_OPTIONS" in none | off) KB_OPTIONS="" ;; esac

	while :; do
		MOD=$(ask "Modifier (Alt or Super)" "$MOD")
		case "${MOD,,}" in
			alt | mod1) MOD="Alt"; break ;;
			super | win | mod4) MOD="Super"; break ;;
			*) echo "    Use Alt or Super." >&2 ;;
		esac
	done

	TERM_CMD=$(ask "Terminal" "$TERM_CMD")
	HEIGHT=$(ask "Bar height in px" "$HEIGHT")
	FONT=$(ask "Bar font size" "$FONT")
	WALL=$(ask "Wallpaper folder" "$WALL")

	if has_battery; then
		BATTERY=$(ask "Show battery module? (yes/no)" "${BATTERY:+yes}")
		case "${BATTERY,,}" in
			yes | y | true | on | 1) BATTERY="battery" ;;
			*) BATTERY="" ;;
		esac
	else
		BATTERY=""
	fi

	THEME=$(ask "Default theme" "$THEME")
	echo
fi

# Normalize and validate.
case "${MOD,,}" in
	alt | mod1) MOD="Alt"; I3_MOD="Mod1" ;;
	super | win | mod4) MOD="Super"; I3_MOD="Mod4" ;;
	*) echo "!! unknown modifier '$MOD', using Alt" >&2; MOD="Alt"; I3_MOD="Mod1" ;;
esac

[[ -n "$LAYOUT" ]] || LAYOUT="us"
[[ "$HEIGHT" =~ ^[0-9]+$ ]] || { echo "!! bar height must be a number, using 26" >&2; HEIGHT=26; }
[[ "$FONT" =~ ^[0-9]+$ ]] || { echo "!! bar font size must be a number, using 9" >&2; FONT=9; }

case "$WALL" in
	"~/"*) WALL="$HOME/${WALL#\~/}" ;;
	"~") WALL="$HOME" ;;
esac

if ! command -v "$TERM_CMD" >/dev/null 2>&1; then
	echo "!! '$TERM_CMD' is not installed; installing it is your responsibility." >&2
fi

if [[ -f "$DOTS/polybar/themes/$THEME.ini" ]]; then
	:
else
	echo "!! unknown theme '$THEME', using gray" >&2
	THEME="gray"
fi

mkdir -p "$(dirname "$SETTINGS")" "$(dirname "$LOCAL_CONF")"

# settings.sh is read by launch.sh, wallpaper.sh, scratchpad.sh, keyboard.sh.
{
	echo "# Generated by setup.sh -- re-run it to change these values."
	printf 'export KBD_LAYOUT=%q\n' "$LAYOUT"
	printf 'export KBD_OPTIONS=%q\n' "$KB_OPTIONS"
	printf 'export MODIFIER=%q\n' "$MOD"
	printf 'export TERMINAL=%q\n' "$TERM_CMD"
	printf 'export BAR_HEIGHT=%q\n' "$HEIGHT"
	printf 'export BAR_FONT=%q\n' "$FONT"
	printf 'export BAR_BATTERY=%q\n' "$BATTERY"
	printf 'export WALLPAPER_DIR=%q\n' "$WALL"
	printf 'export DEFAULT_THEME=%q\n' "$THEME"
} > "$SETTINGS.tmp"
mv "$SETTINGS.tmp" "$SETTINGS"

# i3 reads this through "include ~/.config/i3/local.conf".
{
	echo "# Generated by setup.sh -- re-run it to change these values."
	printf 'set $mod %s\n' "$I3_MOD"
	printf 'set $term %s\n' "$TERM_CMD"
} > "$LOCAL_CONF.tmp"
mv "$LOCAL_CONF.tmp" "$LOCAL_CONF"

# rofi uses its own config for launching terminal programs.
if [[ -d "$CONFIG_DIR/rofi" ]]; then
	{
		echo "/* Generated by setup.sh -- re-run it to change this value. */"
		printf 'configuration { terminal: "%s"; }\n' "$TERM_CMD"
	} > "$ROFI_LOCAL.tmp"
	mv "$ROFI_LOCAL.tmp" "$ROFI_LOCAL"
fi

echo "==> Settings:"
printf '    modifier    %s (%s)\n' "$MOD" "$I3_MOD"
printf '    keyboard    %s' "$LAYOUT"
[[ -n "$KB_OPTIONS" ]] && printf ' (%s)' "$KB_OPTIONS"
printf '\n'
printf '    terminal    %s\n' "$TERM_CMD"
printf '    bar         %spx, font %s\n' "$HEIGHT" "$FONT"
printf '    battery     %s\n' "$([[ -n "$BATTERY" ]] && echo shown || echo hidden)"
printf '    wallpapers  %s\n' "$WALL"
printf '    theme       %s\n' "$THEME"
echo

# Apply the theme now if the configs are already linked.
if [[ -d "$CONFIG_DIR/polybar" && -x "$DOTS/polybar/scripts/theme.sh" ]]; then
	if ! "$DOTS/polybar/scripts/theme.sh" "$THEME" >/dev/null 2>&1; then
		echo "!! could not apply the theme now; it will apply at next login." >&2
	fi
fi

echo "Done. Reload i3 to apply: Alt+Shift+C (or i3-msg reload)."
