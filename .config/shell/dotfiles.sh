# shellcheck shell=sh
# vi: set ft=sh:
#
# The dotfiles command: git with the bare repository in ~/.dotfiles and $HOME
# as the work tree. Sourced by .zshrc and .bashrc; keep it plain POSIX sh.
#
# Because the work tree is $HOME, refuse 'clean', which would delete every
# untracked file under it (and with -x, everything in .dot-gitignore too).
# Drop any old alias first, or it would expand inside the definition when
# this file is re-sourced.

unalias dotfiles 2>/dev/null

dotfiles() {
    # Find the git subcommand: skip global options, and the separate value
    # taken by the ones that have one.
    # 'local' isn't POSIX, but zsh, bash, dash and busybox ash all have it,
    # and without it these would clobber the interactive shell's variables.
    # shellcheck disable=SC3043
    local arg cmd='' skip=''
    for arg in "$@"; do
        if [ -n "$skip" ]; then skip=; continue; fi
        case $arg in
            -C|-c|--git-dir|--work-tree|--namespace|--config-env) skip=1 ;;
            -*) ;;
            *) cmd=$arg; break ;;
        esac
    done
    # Refuse clean, run directly or through a git alias.
    case " $cmd $(git --git-dir="$HOME/.dotfiles/" config --get "alias.$cmd" 2>/dev/null) " in
        *" clean "*)
            echo "dotfiles: refusing to run clean (work tree is \$HOME)" >&2
            return 1 ;;
    esac
    git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" "$@"
}
