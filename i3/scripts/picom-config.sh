#!/usr/bin/env bash
# Build the picom config for the current effects mode and print its path.
#
# Modes (state file ~/.cache/i3-dots/effects):
#   light  default, cheap: shadows only, no blur/fading/animations
#   full   eye candy: blur, fading and animations (picom-heavy.conf)
#   off    no effects at all (compositor still runs, so no tearing)
#
# Output: ~/.cache/i3dots/picom.conf
# Used by picom-guard.sh and toggle.sh, so the chosen mode survives i3
# reloads and logins.
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/picom"
light_conf="$config_dir/picom.conf"
heavy_conf="$config_dir/picom-heavy.conf"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/i3dots"
state_file="${XDG_CACHE_HOME:-$HOME/.cache}/i3-dots/effects"
gen="$cache/picom.conf"

if [[ ! -r "$light_conf" ]]; then
	printf 'picom-config: cannot read %s\n' "$light_conf" >&2
	exit 1
fi

mode=$(cat "$state_file" 2>/dev/null || echo light)
mkdir -p "$cache"

case "$mode" in
	full)
		if [[ -r "$heavy_conf" ]]; then
			cp "$heavy_conf" "$gen"
		else
			cp "$light_conf" "$gen"
		fi
		;;
	off)
		# Keep the compositor running (tear-free) but disable every effect.
		sed \
			-e 's/^shadow = true;/shadow = false;/' \
			-e 's/^fading = true;/fading = false;/' \
			-e 's/^blur-background = true;/blur-background = false;/' \
			-e 's/^corner-radius = .*/corner-radius = 0;/' \
			-e 's/^detect-rounded-corners = .*/detect-rounded-corners = false;/' \
			-e 's/shadow = true;/shadow = false;/g' \
			-e 's/fade = true;/fade = false;/g' \
			"$light_conf" > "$gen"
		;;
	*)
		cp "$light_conf" "$gen"
		;;
esac

printf '%s\n' "$gen"
