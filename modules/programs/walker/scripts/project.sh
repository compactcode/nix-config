#!/usr/bin/env bash
# pick a project, open it in herdr and focus the herdr window

main() {
  local scripts="${XDG_CONFIG_HOME:-$HOME/.config}/herdr/scripts"
  local projects selected

  projects=$(zoxide query -l | rg "$XDG_PROJECTS_DIR")
  selected=$(echo "${projects}" | walker --dmenu -p 'Projects')
  [[ -n $selected ]] || return 0

  "$scripts/herdr-open.sh" "$selected" || return 1

  if hyprctl clients -j | jq -e 'any(.[]; .class == "herdr")' >/dev/null; then
    hyprctl dispatch "hl.dsp.focus({ window = 'class:herdr' })"
  else
    # new windows open on the active workspace
    hyprctl dispatch "hl.dsp.focus({ workspace = 2 })"
    hyprctl dispatch "hl.dsp.exec_cmd([==[kitty --class herdr $scripts/herdr-attach.sh]==])"
  fi
}

main
