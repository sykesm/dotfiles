# shellcheck shell=bash
# vi: set ft=sh:

if hash nvim 2>/dev/null; then
    export VISUAL=nvim
elif hash vim 2>/dev/null; then
    export VISUAL=vim
elif hash vi 2>/dev/null; then
    export VISUAL=vi
fi
