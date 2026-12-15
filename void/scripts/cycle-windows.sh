#!/bin/sh
# Alt+Tab for void/hyprland.conf: focus the next (1) or previous (-1) window on
# the current workspace only, ordered left to right, then top to bottom.
# Same behaviour as the Lua cycle_windows() in hyprland.lua. Needs jq.
step=${1:-1}
ws=$(hyprctl -j activeworkspace | jq '.id') || exit 0
active=$(hyprctl -j activewindow | jq -r '.address // ""')

next=$(hyprctl -j clients | jq -r --argjson ws "$ws" --arg active "$active" --argjson step "$step" '
    [ .[] | select(.mapped and (.hidden | not) and .workspace.id == $ws) ]
    | sort_by(.at[0], .at[1])
    | if length < 2 then empty else
        (map(.address) | index($active)) as $cur
        | if $cur == null then .[0].address
          else .[(($cur + $step) % length + length) % length].address end
      end')

[ -n "$next" ] && hyprctl dispatch focuswindow "address:$next" >/dev/null
