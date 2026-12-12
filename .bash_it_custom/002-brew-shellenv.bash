# vi: set ft=sh:

# Apple silicon, Intel macOS, Linuxbrew (shared), Linuxbrew (per user).
if [[ -z "${HOMEBREW_PREFIX}" ]] || [[ ! ":$PATH:" == *":${HOMEBREW_PREFIX}/bin:"* ]]; then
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
