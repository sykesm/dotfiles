# vi: set ft=zsh:

if [ -z "$XDG_CONFIG_HOME" ]; then
    export XDG_CONFIG_HOME="$HOME/.config"
fi

if [ -z "$XDG_DATA_HOME" ]; then
    export XDG_DATA_HOME="$HOME/.local/share"
fi

if [ -z "$XDG_CACHE_HOME" ]; then
    export XDG_CACHE_HOME="$HOME/.cache"
fi

# Apple silicon, Intel macOS, Linuxbrew (shared), Linuxbrew (per user).
if [[ -z "$HOMEBREW_PREFIX" || ":$PATH:" != *":$HOMEBREW_PREFIX/bin:"* ]]; then
    for brew in /opt/homebrew/bin/brew \
                /usr/local/bin/brew \
                /home/linuxbrew/.linuxbrew/bin/brew \
                "$HOME/.linuxbrew/bin/brew"; do
        if [[ -x "$brew" ]]; then
            eval "$("$brew" shellenv)"
            break
        fi
    done
    unset brew
fi

if [[ -d "$HOMEBREW_PREFIX/share/zsh/site-functions" ]]; then
  fpath+=("$HOMEBREW_PREFIX/share/zsh/site-functions")
fi
