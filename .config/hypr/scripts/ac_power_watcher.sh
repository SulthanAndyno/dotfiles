#!/usr/bin/env bash
# Auto-switch power profile & eDP-1 refresh rate on AC/battery changes without logout.

AC_PATH="/sys/class/power_supply/ACAD/online"
LOCK_FILE="${XDG_RUNTIME_DIR:-/tmp}/ac_power_watcher.pid"

if [[ -f "$LOCK_FILE" ]] && kill -0 "$(cat "$LOCK_FILE" 2>/dev/null)" 2>/dev/null; then
    exit 0
fi
echo $$ > "$LOCK_FILE"
trap 'rm -f "$LOCK_FILE"' EXIT

last_state=""

apply_power_state() {
    local online
    online="$(cat "$AC_PATH" 2>/dev/null || echo "1")"
    [[ "$online" == "$last_state" ]] && return
    last_state="$online"

    if [[ "$online" == "1" ]]; then
        powerprofilesctl set performance >/dev/null 2>&1 || true
        hyprctl keyword monitor "eDP-1,1920x1080@144,0x0,1" >/dev/null 2>&1 || true
    else
        powerprofilesctl set balanced >/dev/null 2>&1 || true
        hyprctl keyword monitor "eDP-1,1920x1080@60,0x0,1" >/dev/null 2>&1 || true
    fi
}

apply_power_state

upower --monitor | while IFS= read -r _line; do
    apply_power_state
done
