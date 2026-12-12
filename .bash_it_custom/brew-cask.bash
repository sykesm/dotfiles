# shellcheck shell=bash
# vi: set ft=sh:

if [[ $OSTYPE == darwin* ]]; then
  export HOMEBREW_CASK_OPTS="--appdir=/Applications"
fi
