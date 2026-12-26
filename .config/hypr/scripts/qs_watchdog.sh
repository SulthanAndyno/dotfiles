#!/usr/bin/env bash
# Keep Quickshell (ii) alive while Hyprland is running so a crash never leaves an empty desktop.
LOCKFILE="/run/user/$(id -u)/qs_ii_watchdog.lock"
exec 9>"$LOCKFILE"
flock -n 9 || exit 0

while pgrep -x Hyprland >/dev/null 2>&1; do
    if ! pgrep -u "$USER" -a -x qs 2>/dev/null | grep -q -- "-c ii"; then
        qs -c ii >/dev/null 2>&1 || true
        sleep 1
    else
        sleep 2
    fi
done
