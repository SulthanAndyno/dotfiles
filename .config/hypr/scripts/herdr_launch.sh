#!/usr/bin/env bash
# Focus an open Kitty window running herdr, or attach to herdr server in single-instance Kitty.
ADDR=$(hyprctl clients -j 2>/dev/null | jq -r '[.[] | select(.class == "herdr_tui" or (.title | test("herdr"; "i")))][0].address // empty')
if [ -n "$ADDR" ]; then
    hyprctl eval "hl.dispatch(hl.dsp.focus({ window = \"address:${ADDR}\" }))" >/dev/null 2>&1
else
    exec kitty -1 --class herdr_tui -e /home/Shuu/.local/bin/herdr
fi
