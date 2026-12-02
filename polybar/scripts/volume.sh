#!/bin/sh
# Volume label + controls that work on PulseAudio and PipeWire, and keep
# showing a label even when the audio server is briefly unavailable.
#
# Usage: volume.sh          print the label (used by polybar)
#        volume.sh watch    keep printing the label on every volume change
#        volume.sh up|down  change volume
#        volume.sh mute     toggle mute
#
# Tries pactl first, then wpctl/PipeWire, then falls back to a static label.
# This is why the module no longer disappears on NixOS/Void when the default
# sink briefly vanishes or polybar was built without PulseAudio support.

pct_from_pactl() {
	pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null |
		awk 'match($0, /[0-9]+%/) { print substr($0, RSTART, RLENGTH); exit }'
}

pct_from_wpctl() {
	wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null |
		awk 'NF >= 2 { v = $2 * 100; printf "%d%%\n", v }'
}

label() {
	if command -v pactl >/dev/null 2>&1; then
		if [ "$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null)" = "Mute: yes" ]; then
			printf 'muted'
			return
		fi
		pct=$(pct_from_pactl)
		[ -n "$pct" ] && { printf '%s' "$pct"; return; }
	fi

	if command -v wpctl >/dev/null 2>&1; then
		out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
		case "$out" in
			*'[MUTED]'*) printf 'muted'; return ;;
		esac
		pct=$(printf '%s\n' "$out" | awk 'NF >= 2 { v = $2 * 100; printf "%d%%\n", v }')
		[ -n "$pct" ] && { printf '%s' "$pct"; return; }
	fi

	# Audio server is not reachable right now: keep the module visible
	# instead of letting polybar drop the label.
	printf 'vol'
}

refresh() {
	command -v polybar-msg >/dev/null 2>&1 &&
		polybar-msg action '#volume.hook.0' >/dev/null 2>&1 || true
}

emit() {
	label
	printf '\n'
}

# Event-driven mode for polybar (tail = true). Reacts immediately to sink
# changes instead of waiting for a polling interval. Falls back to polling if
# pactl is unavailable, and reconnects when the audio server restarts.
watch() {
	# Exit (and kill pactl subscribe) when the polybar that spawned us goes away.
	parent=$PPID
	main_pid=$$
	(
		while kill -0 "$parent" 2>/dev/null; do sleep 1; done
		pkill -P "$main_pid" -f 'pactl subscribe' 2>/dev/null || true
		kill -9 "$main_pid" 2>/dev/null || true
	) &
	trap 'pkill -P $$ -f "pactl subscribe" 2>/dev/null || true' EXIT INT TERM

	emit
	if command -v pactl >/dev/null 2>&1 && pactl info >/dev/null 2>&1; then
		while :; do
			pactl subscribe 2>/dev/null |
				while IFS= read -r event; do
					case "$event" in
						*sink*|*server*) emit ;;
					esac
				done
			sleep 1
			emit
		done
	else
		while :; do
			sleep 2
			emit
		done
	fi
}

control() {
	case "$1" in
		up)
			if command -v pactl >/dev/null 2>&1 &&
				pactl set-sink-volume @DEFAULT_SINK@ +5% 2>/dev/null; then
				:
			elif command -v wpctl >/dev/null 2>&1; then
				wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ 2>/dev/null || true
			fi
			;;
		down)
			if command -v pactl >/dev/null 2>&1 &&
				pactl set-sink-volume @DEFAULT_SINK@ -5% 2>/dev/null; then
				:
			elif command -v wpctl >/dev/null 2>&1; then
				wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- 2>/dev/null || true
			fi
			;;
		mute)
			if command -v pactl >/dev/null 2>&1 &&
				pactl set-sink-mute @DEFAULT_SINK@ toggle 2>/dev/null; then
				:
			elif command -v wpctl >/dev/null 2>&1; then
				wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle 2>/dev/null || true
			fi
			;;
	esac
	refresh
}

case "${1:-}" in
	up|down|mute) control "$1" ;;
	watch) watch ;;
	*) label ;;
esac
