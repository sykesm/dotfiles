# shellcheck shell=bash disable=SC1090,SC1091
# vi: set ft=sh:

if ! shopt -oq posix; then
    # Use homebrew bash-completions if available
    if [[ -n "$HOMEBREW_PREFIX" && -f "$HOMEBREW_PREFIX/etc/bash_completion" ]]; then
        source "$HOMEBREW_PREFIX/etc/bash_completion"
    fi

    if [[ -f /usr/share/bash-completion/bash_completion ]]; then
        . /usr/share/bash-completion/bash_completion
    elif [[ -f /etc/bash_completion ]]; then
        . /etc/bash_completion
    fi

    if [[ -d "$HOME/.bash_completion.d" ]]; then
        for i in "$HOME"/.bash_completion.d/*; do
            [ -f "$i" ] && source "$i"
        done
    fi
fi
