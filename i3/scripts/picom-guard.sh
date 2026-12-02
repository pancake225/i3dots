#!/usr/bin/env bash
# Start picom only when it is not already running.
# Keeps i3 reloads from spawning duplicate compositors.
set -euo pipefail

if pgrep -u "$UID" -x picom >/dev/null; then
	exit 0
fi

scripts="${XDG_CONFIG_HOME:-$HOME/.config}/i3/scripts"
config=$("$scripts/picom-config.sh")

exec picom --config "$config" -b
