# shellcheck shell=bash
# vi: set ft=sh:

# Configure direnv when available
if hash direnv 2>/dev/null; then
  eval "$(direnv hook bash)"
fi
