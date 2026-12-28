# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
*i*) ;;
*) return ;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=9000
HISTFILESIZE=9000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
  debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
xterm-color | *-256color) color_prompt=yes ;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
  if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
    # We have color support; assume it's compliant with Ecma-48
    # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
    # a case would tend to support setf rather than setaf.)
    color_prompt=yes
  else
    color_prompt=
  fi
fi

if [ "$color_prompt" = yes ]; then
  PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
  PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm* | rxvt*)
  PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
  ;;
*) ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
  test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
  alias ls='ls --color=auto'
  #alias dir='dir --color=auto'
  #alias vdir='vdir --color=auto'

  alias grep='grep --color=auto'
  alias fgrep='fgrep --color=auto'
  alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.config/me/ips ]; then
  . ~/.config/me/ips
else
  echo "~/.config/me/ips does not exist. SSH aliases will not work."
fi

if [ -f ~/.bash_aliases ]; then
  . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi
# shellcheck disable=SC2034

# If not running interactively, don't do anything
case $- in
*i*) ;;
*) return ;;
esac

# Path to the bash it configuration
BASH_IT="$HOME/.bash_it"

# Lock and Load a custom theme file.
# Leave empty to disable theming.
# location "$BASH_IT"/themes/
export BASH_IT_THEME='zork'

# Some themes can show whether `sudo` has a current token or not.
# Set `$THEME_CHECK_SUDO` to `true` to check every prompt:
#THEME_CHECK_SUDO='true'

# (Advanced): Change this to the name of your remote repo if you
# cloned bash-it with a remote other than origin such as `bash-it`.
#BASH_IT_REMOTE='bash-it'

# (Advanced): Change this to the name of the main development branch if
# you renamed it or if it was changed for some reason
#BASH_IT_DEVELOPMENT_BRANCH='master'

# Your place for hosting Git repos. I use this for private repos.
#GIT_HOSTING='git@git.domain.com'

# Don't check mail when opening terminal.
unset MAILCHECK

# Change this to your console based IRC client of choice.
export IRC_CLIENT='irssi'

# Set this to the command you use for todo.txt-cli
TODO="t"

# Set this to the location of your work or project folders
#BASH_IT_PROJECT_PATHS="${HOME}/Projects:/Volumes/work/src"

# Set this to false to turn off version control status checking within the prompt for all themes
#SCM_CHECK=true

# Set to actual location of gitstatus directory if installed
#SCM_GIT_GITSTATUS_DIR="$HOME/gitstatus"
# per default gitstatus uses 2 times as many threads as CPU cores, you can change this here if you must
#export GITSTATUS_NUM_THREADS=8

# If your theme use command duration, uncomment this to
# enable display of last command duration.
#BASH_IT_COMMAND_DURATION=true
# You can choose the minimum time in seconds before
# command duration is displayed.
#COMMAND_DURATION_MIN_SECONDS=1

# Set Xterm/screen/Tmux title with shortened command and directory.
# Uncomment this to set.
#SHORT_TERM_LINE=true

# Set vcprompt executable path for scm advance info in prompt (demula theme)
# https://github.com/djl/vcprompt
#VCPROMPT_EXECUTABLE=~/.vcprompt/bin/vcprompt

# (Advanced): Uncomment this to make Bash-it reload itself automatically
# after enabling or disabling aliases, plugins, and completions.
# BASH_IT_AUTOMATIC_RELOAD_AFTER_CONFIG_CHANGE=1

# Uncomment this to make Bash-it create alias reload.
# BASH_IT_RELOAD_LEGACY=1

# Load Bash It
source "${BASH_IT?}/bash_it.sh"
source -- ~/.local/share/blesh/ble.sh

# Shared environment (PATH, toolchains) for this shell; also sourced by
# ~/.profile so login/GUI sessions see the same tools as terminals.
[ -f "$HOME/.config/me/env.sh" ] && . "$HOME/.config/me/env.sh"

# NVM (interactive only; not loaded by GUI/login sessions)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion

if [ -d "$HOME/tools/bash_funcs" ]; then
  for file in $HOME/tools/bash_funcs/*.sh; do
    if [ -f "$file" ] && [ -r "$file" ]; then
      source "$file" || echo "Failed to source $file"
    fi
  done
fi

bind 'set completion-ignore-case on'

umask 002

# Nim toolchain (choosenim). Also exported from ~/.profile, but interactive
# non-login shells only read this file. See ~/code/postterm/.llm/plan.md A.1.
case ":$PATH:" in
*":$HOME/.nimble/bin:"*) ;;
*) export PATH="$HOME/.nimble/bin:$PATH" ;;
esac

export EDITOR=nvim

# OpenCode Go live shared-pool usage checker (reads stored key via stdin, never argv)
go-usage() {
  python3 - <<'PY'
import datetime, json, subprocess, sys

try:
    exported = subprocess.check_output(["opencode", "auth", "export"], text=True, stderr=subprocess.PIPE)
    items = json.loads(exported)
except Exception as exc:
    print(f"Failed to read OpenCode auth credentials: {exc}", file=sys.stderr)
    sys.exit(1)

go = next((i for i in items if i.get("integrationID") == "opencode-go" and i.get("active")), None)
if not go:
    go = next((i for i in items if i.get("integrationID") == "opencode-go"), None)

key = (go or {}).get("value", {}).get("key")
if not key:
    print("No active 'opencode-go' API key found. Run: opencode auth login", file=sys.stderr)
    sys.exit(1)

escaped_key = key.replace("\\", "\\\\").replace('"', '\\"')
curl_cfg = f'header = "Authorization: Bearer {escaped_key}"\n'
res = subprocess.run(
    [
        "curl",
        "-sS",
        "-w",
        "\n%{http_code}",
        "-K",
        "-",
        "-H",
        "User-Agent: opencode/2.3.2",
        "https://opencode.ai/zen/go/v1/usage",
    ],
    input=curl_cfg,
    text=True,
    capture_output=True,
)
if res.returncode != 0:
    print(f"curl failed: {res.stderr.strip()}", file=sys.stderr)
    sys.exit(res.returncode)

body, _, status = res.stdout.rpartition("\n")
if status != "200":
    print(f"OpenCode Go usage API returned HTTP {status}: {body[:200]}", file=sys.stderr)
    sys.exit(1)

usage = json.loads(body).get("usage", {})
for label, key_name in [("Rolling (5h)", "rolling"), ("Weekly", "weekly"), ("Monthly", "monthly")]:
    info = usage.get(key_name, {})
    pct = info.get("percent", "?")
    st = info.get("status", "?")
    raw_ts = info.get("resetsAt")
    if raw_ts:
        dt = datetime.datetime.fromisoformat(raw_ts.replace("Z", "+00:00")).astimezone()
        reset_str = dt.strftime("%Y-%m-%d %H:%M %Z")
    else:
        reset_str = "unknown"
    print(f"{label:<13}: {pct:>3}%  (status={st}, resets {reset_str})")
PY
}

