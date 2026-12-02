#!/usr/bin/env bash
# Quick toggles: gaps, polybar, picom, effects.
# Usage: toggle.sh [gaps|polybar|picom|effects]
set -euo pipefail

state_dir="${XDG_CACHE_HOME:-$HOME/.cache}/i3-dots"
gaps_file="$state_dir/gaps"
effects_file="$state_dir/effects"
polybar_state="$state_dir/polybar"
mkdir -p "$state_dir"

scripts="${XDG_CONFIG_HOME:-$HOME/.config}/i3/scripts"

notify() {
	command -v notify-send >/dev/null 2>&1 &&
		notify-send -a toggle "$@" 2>/dev/null || true
}

# Kill picom and let picom-guard start it again with the freshly generated
# config. The loop avoids racing the compositor's shutdown.
restart_picom() {
	killall -q picom 2>/dev/null || true
	for _ in $(seq 1 50); do
		pgrep -u "$UID" -x picom >/dev/null || break
		sleep 0.05
	done
	"$scripts/picom-guard.sh"
}

toggle_gaps() {
	if [[ "$(cat "$gaps_file" 2>/dev/null || echo on)" == "on" ]]; then
		i3-msg 'gaps inner all set 0; gaps outer all set 0' >/dev/null
		echo off > "$gaps_file"
		notify "Gaps off"
	else
		i3-msg 'gaps inner all set 10; gaps outer all set 5' >/dev/null
		echo on > "$gaps_file"
		notify "Gaps on"
	fi
}

polybar_msg() {
	if command -v timeout >/dev/null 2>&1; then
		timeout 1 polybar-msg "$@" >/dev/null 2>&1
	else
		polybar-msg "$@" >/dev/null 2>&1
	fi
}

toggle_polybar() {
	local launch="${XDG_CONFIG_HOME:-$HOME/.config}/polybar/launch.sh"
	local state

	# Not running: start it.
	if ! pgrep -u "$UID" -x polybar >/dev/null; then
		"$launch"
		echo shown > "$polybar_state"
		notify "Polybar shown"
		return
	fi

	# Running: hide/show instantly through IPC. If the bar's tray teardown is
	# wedged, fall back to the force-stop path in launch.sh.
	state=$(cat "$polybar_state" 2>/dev/null || echo shown)
	if [[ "$state" == "shown" ]]; then
		if polybar_msg cmd hide; then
			echo hidden > "$polybar_state"
			notify "Polybar hidden"
		else
			"$launch" --stop
			echo hidden > "$polybar_state"
			notify "Polybar hidden"
		fi
	else
		if polybar_msg cmd show; then
			echo shown > "$polybar_state"
			notify "Polybar shown"
		else
			"$launch"
			echo shown > "$polybar_state"
			notify "Polybar shown"
		fi
	fi
}

toggle_picom() {
	if pgrep -u "$UID" -x picom >/dev/null; then
		killall -q picom 2>/dev/null || true
		notify "Compositor off"
	else
		"$scripts/picom-guard.sh"
		notify "Compositor on"
	fi
}

# Cycle effects: light (default) -> off -> full -> light.
toggle_effects() {
	local current next
	current=$(cat "$effects_file" 2>/dev/null || echo light)
	case "$current" in
		light) next=off ;;
		off)   next=full ;;
		*)     next=light ;;
	esac
	echo "$next" > "$effects_file"
	restart_picom
	case "$next" in
		light) notify "Effects: light (shadows only)" ;;
		full)  notify "Effects: full (blur + animations)" ;;
		off)   notify "Effects: off" ;;
	esac
}

case "${1:-}" in
	gaps) toggle_gaps ;;
	polybar) toggle_polybar ;;
	picom) toggle_picom ;;
	effects) toggle_effects ;;
	*)
		printf 'Usage: %s [gaps|polybar|picom|effects]\n' "$(basename "$0")" >&2
		exit 1
		;;
esac
