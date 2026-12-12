# shellcheck shell=bash disable=SC1090,SC1091
# vi: set ft=sh:

if [ -d "$HOME/.config/nvm" ]; then
    export NVM_DIR="$HOME/.config/nvm"
elif [ -d "$HOME/.nvm" ]; then
    export NVM_DIR="$HOME/.nvm"
fi

if [ -s "$NVM_DIR/nvm.sh" ]; then
    _nvm_sh="$NVM_DIR/nvm.sh"
elif [ -n "$HOMEBREW_PREFIX" ] && [ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ]; then
    _nvm_sh="$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
fi

# Find the installed Node that nvm's default alias names, following alias
# files (default -> lts/hydrogen -> v18.16.0), and set _nvm_node to its
# directory. Fails when that can't be worked out without nvm itself.
_nvm_default_node() {
    local name=default i matches
    for i in 1 2 3 4 5; do
        [ -r "$NVM_DIR/alias/$name" ] || break
        read -r name <"$NVM_DIR/alias/$name"
    done
    case $name in
        v[0-9]* | [0-9]*) ;;
        *) return 1 ;;
    esac
    matches=("$NVM_DIR/versions/node/v${name#v}" "$NVM_DIR"/versions/node/v"${name#v}".*)
    for i in "${matches[@]}"; do
        [ -d "$i" ] || continue
        if [ -n "${_nvm_node:-}" ]; then
            unset _nvm_node
            return 1 # more than one match, such as 18 with 18.16 and 18.17
        fi
        _nvm_node=$i
    done
    [ -n "${_nvm_node:-}" ]
}

# Loading nvm takes ~50 ms, so put the default Node on PATH as nvm would and
# load nvm itself the first time it, or its completion, is used.
if [ -n "${_nvm_sh:-}" ]; then
    if _nvm_default_node; then
        export NVM_BIN="$_nvm_node/bin" NVM_INC="$_nvm_node/include/node" NVM_CD_FLAGS=
        export PATH="$NVM_BIN:$PATH"
        export MANPATH="$_nvm_node/share/man:${MANPATH:-}"
        unset _nvm_node

        _nvm_lazy_load() {
            unset -f nvm
            source "$_nvm_sh" --no-use
            if declare -F __nvm_complete_command >/dev/null; then
                complete -o default -F __nvm_complete_command nvm
            fi
        }
        nvm() {
            _nvm_lazy_load
            nvm "$@"
        }
        _nvm_lazy_complete() {
            _nvm_lazy_load
            __nvm_complete_command "$@"
        }
    else
        source "$_nvm_sh"
    fi
fi
unset -f _nvm_default_node

# nvm's completion only sets itself up once an nvm command exists, so this
# comes after the wrapper above. Its completion calls nvm's own functions, so
# with the wrapper, completing loads nvm first.
if [ -n "$HOMEBREW_PREFIX" ] && [ -s "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" ]; then
    source "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm"
    if declare -F _nvm_lazy_complete >/dev/null && declare -F __nvm_complete_command >/dev/null; then
        complete -o default -F _nvm_lazy_complete nvm
    fi
fi
