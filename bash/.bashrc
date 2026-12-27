# shellcheck shell=bash disable=SC2034,SC2155

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Disable XON/XOFF so we can send ^S for forward search
stty -ixon

# shellcheck source=.bash_aliases
[[ -f ~/.bash_aliases ]] && . ~/.bash_aliases

# shellcheck source=/dev/null
[[ -f /usr/share/doc/pkgfile/command-not-found.bash ]] && \
    . /usr/share/doc/pkgfile/command-not-found.bash

# shellcheck source=/dev/null
[[ -f /usr/share/bash-completion/bash_completion ]] && \
    . /usr/share/bash-completion/bash_completion

function __tf_prompt {
    [[ -d .terraform/ && -r .terraform/environment ]] || return
    local -r workspace="$(< .terraform/environment)"
    echo -n " ($workspace)"
}

PS1='[\u@\h \W]\$ '
if [[ -f /usr/share/git/completion/git-prompt.sh ]]; then
    # shellcheck source=/dev/null
    source /usr/share/git/completion/git-prompt.sh
    GIT_PS1_SHOWDIRTYSTATE=1
    GIT_PS1_SHOWSTASHSTATE=1
    GIT_PS1_SHOWUPSTREAM=auto
    PS1='[\u@\h \W$(__tf_prompt)$(__git_ps1 " (%s)")]\$ '
fi

export EDITOR=nvim
export VISUAL="$EDITOR"
export SYSTEMD_EDITOR="$EDITOR"

export HISTSIZE=40000
export HISTFILESIZE=40000
export HISTCONTROL=ignoreboth:erasedups
export HISTIGNORE="&:[ ]*:exit:[bf]g:history *"
export HISTTIMEFORMAT="%F %T "

export PATH=$PATH:$HOME/bin

export PIP_REQUIRE_VIRTUALENV=true

export GOPATH=$HOME/.local/share/go

export GPG_TTY="$(tty)"

if [[ -n "$SSH_TTY" ]]; then
    export NVIM_NOTTYFAST=1
fi

shopt -s histappend
shopt -s cmdhist
shopt -s dirspell
shopt -s cdspell
shopt -s globstar

tabs -4
