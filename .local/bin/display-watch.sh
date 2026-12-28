#!/usr/bin/env bash
set -uo pipefail

state_file="${XDG_STATE_HOME:-$HOME/.local/state}/display-watch.fallback"
lock_file="${XDG_RUNTIME_DIR:-/tmp}/display-switch.lock"

exec 9>"$lock_file"

internal=""
external=""

notify() {
  if command -v dunstify >/dev/null 2>&1; then
    dunstify -a "display-watch" "$1" 2>/dev/null
    return 0
  fi
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "display-watch" "$1" 2>/dev/null
    return 0
  fi
  return 0
}

restart_bar() {
  if [ -x "$HOME/.local/bin/polybar-launch.sh" ]; then
    nohup "$HOME/.local/bin/polybar-launch.sh" >/dev/null 2>&1 9>&- &
    disown 2>/dev/null || true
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

sleep 3
ensure_display || true

prime_done=0

while true; do
  if ! flock -w 5 9; then
    sleep 2
    continue
  fi

  if ! xrandr --query >/dev/null 2>&1 && ! ensure_display; then
    flock -u 9
    sleep 2
    continue
  fi

  if [ "$prime_done" = 0 ]; then
    ensure_prime
    prime_done=1
  fi
  find_outputs

  ext_active=0
  int_active=0
  [ -n "$external" ] && output_active "$external" && ext_active=1
  [ -n "$internal" ] && output_active "$internal" && int_active=1

  if [ "$ext_active" = 1 ] && [ "$int_active" = 0 ]; then
    rm -f "$state_file"
  elif [ "$ext_active" = 0 ] && [ "$int_active" = 0 ]; then
    if [ -n "$internal" ]; then
      ensure_prime
      xrandr --output "$internal" --auto --primary 2>/dev/null || true
      [ -n "$external" ] && xrandr --output "$external" --off 2>/dev/null || true
      if [ ! -e "$state_file" ]; then
        mkdir -p "$(dirname "$state_file")"
        touch "$state_file"
        notify "External display lost. Internal screen enabled - open the lid if closed."
        restart_bar
      fi
    elif [ -n "$external" ]; then
      ensure_prime
      xrandr --output "$external" --auto --primary 2>/dev/null || true
      if [ ! -e "$state_file" ]; then
        mkdir -p "$(dirname "$state_file")"
        touch "$state_file"
        notify "Display enabled."
        restart_bar
      fi
    fi
  elif [ "$ext_active" = 1 ] && [ "$int_active" = 1 ] && [ -e "$state_file" ]; then
    rm -f "$state_file"
    xrandr --output "$external" --auto --primary 2>/dev/null || true
    xrandr --output "$internal" --off 2>/dev/null || true
    notify "External display restored."
    restart_bar
  fi

  flock -u 9
  sleep 2
done
