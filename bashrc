# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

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
    xterm-color|*-256color) color_prompt=yes;;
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

# Clarinet completions
source ~/.clarinet.bash

# Git completions
if [ -f /usr/share/bash-completion/completions/git ]; then
    source /usr/share/bash-completion/completions/git
elif [ -f /usr/local/etc/bash_completion.d/git-completion.bash ]; then
    source /usr/local/etc/bash_completion.d/git-completion.bash
elif [ -f ~/.git-completion.bash ]; then
    source ~/.git-completion.bash
fi

# source ~/.git-prompt.sh
# GIT_PS1_SHOWUNTRACKEDFILES=true
# GIT_PS1_SHOWDIRTYSTATE=true
# GIT_PS1_STATESEPARATOR=' / '
## https://github.com/magicmonty/bash-git-prompt
if [ -f "$HOME/.bash-git-prompt/gitprompt.sh" ]; then
    GIT_PROMPT_ONLY_IN_REPO=0
    source "$HOME/.bash-git-prompt/gitprompt.sh"
fi

GIT_PROMPT_THEME=Solarized

# SSH 
if [ -n "$SSH_CONNECTION" ]; then
    SSH_PROMPT=' @ SSH'
else
    SSH_PROMPT=''
fi

# Prompt style
# if [ "$color_prompt" = yes ]; then
#     PROMPT_COMMAND='PS1_CMD1=$(__git_ps1 " (%s)")';
#     PS1='\[\e[38;5;21;1m\]\w\[\e[0m\] |\[\e[48;5;88m\]${PS1_CMD1} \[\e[48;5;53m\]${SSH_PROMPT}\[\e[0m\]: > \n'
# else
#     PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
# fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias ll='ls -alF'
    alias la='ls -A'
    alias l='ls -CF'

    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more aliases
alias winget='winget.exe'
alias tmuxtach='tmux attach -d -t'
alias get_idf='. $HOME/Code/tools/esp-idf/export.sh'
alias netrepl='janet -e "(import spork/netrepl) (netrepl/server)"'
alive-lsp-start() {
  local port=8006
  local log="${XDG_STATE_HOME:-$HOME/.local/state}/alive-lsp.log"

  mkdir -p "$(dirname "$log")"

  if ss -ltn | grep -qE ":${port}([[:space:]]|$)"; then
    echo "Alive LSP ya está escuchando en 127.0.0.1:${port}"
    return 0
  fi

  nohup ros run \
    --eval '(require :asdf)' \
    --eval '(asdf:load-system :alive-lsp)' \
    --eval "(uiop:symbol-call :alive/server :start :port ${port})" \
    --eval '(loop (sleep 3600))' \
    >"$log" 2>&1 &

  disown

  for _ in $(seq 1 150); do
    if ss -ltn | grep -qE ":${port}([[:space:]]|$)"; then
      echo "Alive LSP conectado en 127.0.0.1:${port}"
      return 0
    fi
    sleep 0.2
  done

  echo "Alive LSP no pudo iniciar; revisa: $log" >&2
  return 1
}


# Git aliases
alias gitammend='git commit --amend --no-edit'
alias gaa='git add .'
alias gd='git diff'
alias gds='git diff --staged'
alias gchko='git checkout'
__git_complete gchko _git_checkout
alias gchkb='git checkout -b'
__git_complete gchkb _git_checkout
alias gbr='git branch'
__git_complete gbr  _git_branch

# Git functions
gcm() {
  if [ -z "$1" ]; then
    echo "Uso: gcm \"mensaje\""
    return 1
  fi
  git commit -m "$1"
}

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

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

# Funciones cheveres

link_path() {
    if [ "$#" -ne 2 ]; then
        echo "Uso: link_path ORIGEN DESTINO" >&2
        return 2
    fi

    local origen destino

    origen="$(realpath -m -- "$1")" || return 1
    destino="$(realpath -m -- "$2")" || return 1

    ln -s -- "$origen" "$destino"
}

export PATH="$PATH:$HOME/go/bin:/usr/local/go/bin:/usr/sbin:$HOME/Code/tools/bin:/snap/bin"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
