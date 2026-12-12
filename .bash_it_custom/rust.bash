# shellcheck shell=bash disable=SC1090,SC1091
# vi: set ft=sh:

if [[ -n "$HOMEBREW_PREFIX" && -d "$HOMEBREW_PREFIX/opt/rustup/bin" ]]; then
    if [[ ":$PATH:" != *":$HOMEBREW_PREFIX/opt/rustup/bin:"* ]]; then
        export PATH="$HOMEBREW_PREFIX/opt/rustup/bin:$PATH"
    fi
elif [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi
