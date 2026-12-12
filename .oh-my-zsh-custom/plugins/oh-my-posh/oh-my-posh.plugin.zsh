# vi: set ft=zsh:

# Tweak things if using oh-my-posh for the prompt command
if (( $+commands[oh-my-posh] )) && [[ "$TERM_PROGRAM" != "Apple_Terminal" ]]; then
    unset PS1 PS2             # Prevent registration of git prompt handlers
    DISABLE_AUTO_TITLE=true   # Disable window title support
    omz_termsupport_cwd() { :; } # Remove OSC 7 cwd update

    # 'oh-my-posh init' takes several ms and prints the same line every time,
    # apart from a new POSH_SESSION_ID. Cache the line without the ID, and
    # rebuild it when the config changes, the script it sources goes missing,
    # or oh-my-posh is installed again: installing sets a file's change time
    # (ctime), while package managers keep its build time as the mtime.
    () {
        local config="${XDG_CONFIG_HOME:-$HOME/.config}/oh-my-posh/sykesm.yaml"
        local cache="${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-posh/zsh-init.zsh"
        local -a args=(init zsh)
        [[ -r "$config" ]] && args+=(--config "$config")
        local line
        [[ -s "$cache" ]] && read -r line <"$cache"
        local script="${${line##*source \$\'}%\'}"
        # Only zstat: loading all of zsh/stat would hide the stat command.
        zmodload -F zsh/stat b:zstat 2>/dev/null
        local -a installed built
        if [[ -n "$line" ]]; then
            zstat -A installed +ctime -- "${commands[oh-my-posh]}" 2>/dev/null
            zstat -A built +mtime -- "$cache" 2>/dev/null
        fi
        if [[ ! -r "$script" || ( -r "$config" && "$config" -nt "$cache" ) ]] ||
            (( ${installed[1]:-1} >= ${built[1]:-0} )); then
            line="$(oh-my-posh "${args[@]}")" || return
            line="${line#export POSH_SESSION_ID=\"*\"; }"
            mkdir -p "${cache:h}"
            print -r -- "$line" >| "$cache"
        fi
        # A new session ID per shell, shaped like the UUID oh-my-posh makes:
        # the time in nanoseconds, the process ID, and random bits.
        zmodload -i zsh/datetime
        printf -v POSH_SESSION_ID '%08x-%04x-4%03x-%04x-%04x%08x' \
            $(( 10#${EPOCHREALTIME#*.} % 4294967296 )) $(( $$ % 65536 )) \
            $(( RANDOM % 4096 )) $(( (RANDOM % 16384) | 32768 )) $RANDOM \
            $(( (RANDOM * 65536 + RANDOM) % 4294967296 ))
        export POSH_SESSION_ID
        eval "$line"
    }
fi
