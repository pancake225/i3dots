#!/usr/bin/env bash
# Apply the keyboard layout chosen in setup.sh.
set -euo pipefail

settings="${XDG_CONFIG_HOME:-$HOME/.config}/i3dots/settings.sh"
if [[ -r "$settings" ]]; then
	# shellcheck disable=SC1090
	. "$settings"
fi

layout="${KBD_LAYOUT:-us}"
options="${KBD_OPTIONS:-}"

args=(-layout "$layout")
[[ -n "$options" ]] && args+=(-option "$options")

exec setxkbmap "${args[@]}"
