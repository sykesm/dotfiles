# vi: set ft=sh:

# Set LS_COLORS. dircolors' output depends on the colors file, dircolors
# itself, and TERM and COLORTERM, so it's cached per terminal type rather than
# run in every shell. It's rebuilt when the colors file changes, or when
# dircolors is installed again: installing sets a file's change time (ctime),
# while package managers keep its build time as the modification time.
function setup_dircolors {
    local cmd="$1" src
    local cache="${XDG_CACHE_HOME:-$HOME/.cache}/dircolors/${TERM:-none}-${COLORTERM:-none}.zsh"
    if [[ -e "$HOME/.dir_colors" ]]; then
        src="$HOME/.dir_colors"
    elif [[ -e "$HOME/.dircolors" ]]; then
        src="$HOME/.dircolors"
    fi
    # Only zstat: loading all of zsh/stat would hide the stat command.
    zmodload -F zsh/stat b:zstat 2>/dev/null
    local -a installed built
    if [[ -s "$cache" ]]; then
        zstat -A installed +ctime -- "${commands[$cmd]}" 2>/dev/null
        zstat -A built +mtime -- "$cache" 2>/dev/null
    fi
    if (( ${installed[1]:-1} >= ${built[1]:-0} )) || [[ -n "$src" && "$src" -nt "$cache" ]]; then
        mkdir -p "${cache:h}"
        "$cmd" -b ${src:+"$src"} >| "$cache"
    fi
    source "$cache"
}

if (( $+commands[dircolors] )); then
    setup_dircolors dircolors
elif (( $+commands[gdircolors] )); then
    setup_dircolors gdircolors
fi

# GNU ls (gls on macOS, ls on GNU/Linux) always has --color; otherwise, such
# as BusyBox ls on Alpine, check whether this ls does.
if (( $+commands[gls] )); then
    alias ls='gls --color=auto'
elif [[ $OSTYPE == linux-gnu* ]] || command ls --color /dev/null &>/dev/null; then
    alias ls='ls --color=auto'
fi

unset -f setup_dircolors
