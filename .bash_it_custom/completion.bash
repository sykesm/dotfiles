# shellcheck shell=bash disable=SC1090,SC1091
# vi: set ft=sh:

if ! shopt -oq posix; then
    # bash-it's system completion may have loaded bash-completion already (it
    # does on Linux); loading it a second time costs ~30 ms on a Raspberry Pi.
    if ! declare -F _get_comp_words_by_ref >/dev/null; then
        # Use homebrew bash-completions if available
        if [[ -n "$HOMEBREW_PREFIX" && -f "$HOMEBREW_PREFIX/etc/bash_completion" ]]; then
            source "$HOMEBREW_PREFIX/etc/bash_completion"
        elif [[ -f /usr/share/bash-completion/bash_completion ]]; then
            . /usr/share/bash-completion/bash_completion
        elif [[ -f /etc/bash_completion ]]; then
            . /etc/bash_completion
        fi
    fi

    if [[ -d "$HOME/.bash_completion.d" ]]; then
        for i in "$HOME"/.bash_completion.d/*; do
            [ -f "$i" ] && source "$i"
        done
    fi
fi
