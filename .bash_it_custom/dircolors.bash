# shellcheck shell=bash
# vi: set ft=sh:

# Set LS_COLORS. -b asks for Bourne shell syntax, rather than relying on SHELL.
function setup_dircolors {
    local cmd="$1"
    if [[ -e "$HOME/.dir_colors" ]]; then
        eval "$("$cmd" -b "$HOME/.dir_colors")"
    elif [[ -e "$HOME/.dircolors" ]]; then
        eval "$("$cmd" -b "$HOME/.dircolors")"
    else
        eval "$("$cmd" -b)"
    fi
}

if hash dircolors 2>/dev/null; then
    setup_dircolors dircolors
elif hash gdircolors 2>/dev/null; then
    setup_dircolors gdircolors
fi

# GNU ls (gls on macOS, ls on GNU/Linux) always has --color; otherwise, such
# as BusyBox ls on Alpine, check whether this ls does.
if hash gls 2>/dev/null; then
    alias ls='gls --color=auto'
elif [[ $OSTYPE == linux-gnu* ]] || command ls --color /dev/null &>/dev/null; then
    alias ls='ls --color=auto'
fi

unset -f setup_dircolors
