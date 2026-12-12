#!/usr/bin/env bash
# shellcheck shell=bash disable=SC1091

# If not running interactively, don't do anything
case $- in
  *i*) ;;
    *) return;;
esac

# Source proxy environment if present
if [ -f "${HOME}/.proxy" ]; then
    source "${HOME}/.proxy"
fi

# Path to the bash it configuration
export BASH_IT="$HOME/.bash_it"

# Lock and Load a custom theme file.
# Leave empty to disable theming.
# location /.bash_it/themes/
export BASH_IT_THEME='powerline-multiline'
export POWERLINE_LEFT_PROMPT="hostname scm cwd"
export POWERLINE_PROMPT_CHAR="\$"
export THEME_CHECK_SUDO=false

# (Advanced): Change this to the name of your remote repo if you
# cloned bash-it with a remote other than origin such as `bash-it`.
# export BASH_IT_REMOTE='bash-it'

# Your place for hosting Git repos. Used by the git plugin.
export GIT_HOSTING='git@github.com'

# Don't check mail when opening terminal.
unset MAILCHECK

# Change this to your console based IRC client of choice.
export IRC_CLIENT='irssi'

# Set this to the command you use for todo.txt-cli
export TODO="t"

# Set this to false to turn off version control status checking within the prompt for all themes
export SCM_CHECK=true

# Set Xterm/screen/Tmux title with only a short hostname.
# Uncomment this (or set SHORT_HOSTNAME to something else),
# Will otherwise fall back on $HOSTNAME.
#export SHORT_HOSTNAME=$(hostname -s)

export BASH_IT_CUSTOM=${HOME}/.bash_it_custom

# The dotfiles command (git with $HOME as the work tree), shared with zsh.
if [ -r "$HOME/.config/shell/dotfiles.sh" ]; then
    source "$HOME/.config/shell/dotfiles.sh"
fi

# Set up Homebrew before Bash It, so Bash It can use HOMEBREW_PREFIX instead
# of running 'brew --prefix'. Loading the custom file again later is a no-op.
if [ -r "$BASH_IT_CUSTOM/002-brew-shellenv.bash" ]; then
    source "$BASH_IT_CUSTOM/002-brew-shellenv.bash"
fi
if [ -n "${HOMEBREW_PREFIX:-}" ]; then
    # shellcheck disable=SC2034 # read by bash-it
    BASH_IT_HOMEBREW_PREFIX="$HOMEBREW_PREFIX"
fi

# Load Bash It
source "$BASH_IT"/bash_it.sh
