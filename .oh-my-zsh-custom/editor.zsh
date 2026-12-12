# vi: set ft=zsh:

if (( $+commands[nvim] )); then
    export VISUAL=nvim
elif (( $+commands[vim] )); then
    export VISUAL=vim
elif (( $+commands[vi] )); then
    export VISUAL=vi
fi

export EDITOR="$VISUAL"
