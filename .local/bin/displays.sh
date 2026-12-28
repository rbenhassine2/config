#!/usr/bin/env bash
set -euo pipefail

lock_file="${XDG_RUNTIME_DIR:-/tmp}/display-switch.lock"
exec 9>"$lock_file"
flock -w 10 9

internal=""
external=""

notify() {
  local msg="${1:-}"
  if command -v dunstify >/dev/null 2>&1; then
    dunstify -a "displays" "$msg" 2>/dev/null || true
  elif command -v notify-send >/dev/null 2>&1; then
    notify-send -a "displays" "$msg" 2>/dev/null || true
  fi
}

ensure_display() {
  local sock display
  xrandr --query >/dev/null 2>&1 && return 0

  for sock in /tmp/.X11-unix/X*; do
    [ -S "$sock" ] || continue
    [ "$(stat -c %U "$sock" 2>/dev/null)" = "$(id -un)" ] || continue
    display=":${sock##*X}"
    if DISPLAY="$display" xrandr --query >/dev/null 2>&1; then
      export DISPLAY="$display"
      return 0
    fi
  done

  for sock in /tmp/.X11-unix/X*; do
    [ -S "$sock" ] || continue
    display=":${sock##*X}"
    if DISPLAY="$display" xrandr --query >/dev/null 2>&1; then
      export DISPLAY="$display"
      return 0
    fi
  done

  return 1
}

ensure_prime() {
  local providers nvidia_id modesetting_id
  providers="$(xrandr --listproviders 2>/dev/null || true)"
  nvidia_id="$(printf '%s\n' "$providers" | awk '/name:NVIDIA/ {for (i = 1; i <= NF; i++) if ($i == "id:") {print $(i + 1); exit}}')"
  modesetting_id="$(printf '%s\n' "$providers" | awk '/name:modesetting/ {for (i = 1; i <= NF; i++) if ($i == "id:") {print $(i + 1); exit}}')"

  if [ -n "$nvidia_id" ] && [ -n "$modesetting_id" ]; then
    xrandr --setprovideroutputsource "$modesetting_id" "$nvidia_id" >/dev/null 2>&1 || true
  fi
}

find_outputs() {
  local out
  internal=""
  external=""
  while read -r out; do
    [ -z "$out" ] && continue
    case "$out" in
      eDP-* | LVDS-* | DSI-*)
        [ -z "$internal" ] && internal="$out"
        ;;
      *)
        [ -z "$external" ] && external="$out"
        ;;
    esac
  done < <(xrandr --query 2>/dev/null | awk '/ connected /{print $1}')
}

output_active() {
  xrandr --query 2>/dev/null | grep "^${1} connected" | grep -qE '[0-9]+x[0-9]+\+[0-9]+\+[0-9]+'
}

geom_of() {
  xrandr --query 2>/dev/null | grep "^${1} connected" | grep -oE '[0-9]+x[0-9]+\+[0-9]+\+[0-9]+' | head -n1
}

restart_bar() {
  if [ -x "$HOME/.local/bin/polybar-launch.sh" ]; then
    nohup "$HOME/.local/bin/polybar-launch.sh" >/dev/null 2>&1 9>&- &
    disown 2>/dev/null || true
  fi
}

prepare() {
  if ! ensure_display; then
    notify "No X display found"
    return 1
  fi
  ensure_prime
  find_outputs
}

enable_output() {
  local out="$1" mode
  if xrandr --output "$out" --auto --primary 2>/dev/null; then
    return 0
  fi

  mode="$(xrandr --query 2>/dev/null | awk -v o="$out" '$1 == o {seen = 1; next} seen && /^[[:space:]]+[0-9]+x[0-9]+/ {print $1; exit}')"
  [ -n "$mode" ] || return 1
  xrandr --fb "$mode" >/dev/null 2>&1 || true
  xrandr --output "$out" --mode "$mode" --primary
}

current_state() {
  local ia=0 ea=0
  [ -n "$internal" ] && output_active "$internal" && ia=1
  [ -n "$external" ] && output_active "$external" && ea=1
  if [ "$ea" = 1 ] && [ "$ia" = 0 ]; then
    echo "external"
    return
  fi
  if [ "$ia" = 1 ] && [ "$ea" = 0 ]; then
    echo "internal"
    return
  fi
  if [ "$ia" = 1 ] && [ "$ea" = 1 ]; then
    if [ "$(geom_of "$internal")" = "$(geom_of "$external")" ]; then
      echo "mirror"
    else
      echo "extended"
    fi
    return
  fi
  echo "none"
}

switch_to_external() {
  if [ -z "$external" ]; then
    notify "No external display found"
    return 1
  fi
  if ! enable_output "$external"; then
    notify "Failed to enable external display"
    [ -n "$internal" ] && switch_to_internal
    return 1
  fi
  [ -n "$internal" ] && xrandr --output "$internal" --off >/dev/null 2>&1 || true
  notify "Display: external"
  restart_bar
}

switch_to_internal() {
  if [ -z "$internal" ]; then
    notify "No internal display found"
    return 1
  fi
  if ! enable_output "$internal"; then
    notify "Failed to enable internal display"
    return 1
  fi
  [ -n "$external" ] && xrandr --output "$external" --off >/dev/null 2>&1 || true
  notify "Display: internal"
  restart_bar
}

switch_to_mirror() {
  if [ -z "$external" ] || [ -z "$internal" ]; then
    notify "Cannot mirror: need internal and external displays"
    return 1
  fi
  if ! xrandr --output "$external" --primary --auto --output "$internal" --auto --same-as "$external"; then
    notify "Failed to set mirror mode"
    return 1
  fi
  notify "Display: mirror"
  restart_bar
}

switch_to_extended() {
  if [ -z "$external" ] || [ -z "$internal" ]; then
    notify "Cannot extend: need internal and external displays"
    return 1
  fi
  if ! xrandr --output "$external" --primary --auto --output "$internal" --auto --right-of "$external"; then
    notify "Failed to set extended mode"
    return 1
  fi
  notify "Display: extended"
  restart_bar
}

recover_internal() {
  if [ -z "$internal" ]; then
    notify "No internal display found"
    return 1
  fi
  if ! enable_output "$internal"; then
    notify "Failed to recover internal display"
    return 1
  fi
  [ -n "$external" ] && xrandr --output "$external" --off >/dev/null 2>&1 || true
  notify "Recovery: internal screen enabled. If the lid is closed, open it."
  restart_bar
}

case "${1:-}" in
  auto)
    prepare || exit 1
    if [ -n "$external" ]; then
      switch_to_external
    elif [ -n "$internal" ]; then
      switch_to_internal
    else
      notify "No display found"
      exit 1
    fi
    ;;
  external)
    prepare || exit 1
    switch_to_external
    ;;
  internal)
    prepare || exit 1
    switch_to_internal
    ;;
  mirror)
    prepare || exit 1
    switch_to_mirror
    ;;
  extended)
    prepare || exit 1
    switch_to_extended
    ;;
  recover)
    prepare || exit 1
    recover_internal
    ;;
  cycle)
    prepare || exit 1
    state="$(current_state)"
    case "$state" in
      none)
        if [ -n "$internal" ]; then
          switch_to_internal
        elif [ -n "$external" ]; then
          switch_to_external
        else
          notify "No display found"
          exit 1
        fi
        ;;
      external)
        switch_to_internal
        ;;
      internal)
        if [ -n "$external" ]; then
          switch_to_mirror
        else
          switch_to_internal
        fi
        ;;
      mirror)
        switch_to_extended
        ;;
      extended)
        switch_to_external
        ;;
    esac
    ;;
  *)
    echo "usage: $0 {auto|external|internal|mirror|extended|cycle|recover}" >&2
    exit 1
    ;;
esac
