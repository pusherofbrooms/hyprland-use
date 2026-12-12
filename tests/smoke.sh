#!/usr/bin/env bash
# Exercise the published instructions without a display or real input events.
set -euo pipefail
root=${1:?expected package directory}
for cmd in jq wayland-info grim slurp magick wlrctl wtype xdotool wl-copy wl-paste; do
  command -v "$cmd" >/dev/null || { echo "Missing $cmd" >&2; exit 1; }
done

skills=$(jq -er '.pi.skills[0]' "$root/package.json")
skill="$root/$skills/hyprland-use/SKILL.md"
grep -qx 'name: hyprland-use' "$skill"
grep -q '^description: .' "$skill"
awk '/^```bash$/ {code=1; next} /^```$/ {code=0} code' "$skill" | bash -n

# Only run the keyboard snippet, with stubs even when tested on a live desktop.
route=$(awk '/^backend=/{p=1} p{print} /^esac$/{exit}' "$skill")
[[ $route == backend=*esac ]]
hyprctl() { printf '%s\n' "$window"; }
wtype() { echo "wayland:${!#}"; }
xdotool() { echo "xwayland:${!#}"; }
export -f hyprctl wtype xdotool
export address=0x1 text='two words' window
window='{"address":"0x1","xwayland":false}'
[[ $(bash -euo pipefail -c "$route") == "wayland:$text" ]]
window='{"address":"0x1","xwayland":true}'
[[ $(bash -euo pipefail -c "$route") == "xwayland:$text" ]]
for window in '{"address":"0x2","xwayland":true}' '{"address":"0x1"}' '{}'; do
  if result=$(bash -euo pipefail -c "$route") || [[ -n $result ]]; then
    echo "Expected no typing for $window" >&2
    exit 1
  fi
done
