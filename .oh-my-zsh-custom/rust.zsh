# vi: set ft=zsh:

if [[ -n "$HOMEBREW_PREFIX" && -d "$HOMEBREW_PREFIX/opt/rustup/bin" ]]; then
    if [[ ":$PATH:" != *":$HOMEBREW_PREFIX/opt/rustup/bin:"* ]]; then
        export PATH="$HOMEBREW_PREFIX/opt/rustup/bin:$PATH"
    fi
elif [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi
