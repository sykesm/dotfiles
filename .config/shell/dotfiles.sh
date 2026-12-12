# shellcheck shell=sh
# vi: set ft=sh:
#
# The dotfiles command: git with the bare repository in ~/.dotfiles and $HOME
# as the work tree. Sourced by .zshrc and .bashrc; keep it plain POSIX sh.
#
# Because the work tree is $HOME, refuse 'clean', which would delete every
# untracked file under it (and with -x, everything in .dot-gitignore too),
# and 'stash -u'/'stash -a', which would move them into a stash instead.
# Drop any old alias first, or it would expand inside the definition when
# this file is re-sourced.

unalias dotfiles 2>/dev/null

dotfiles() {
    # Find the git subcommand, then note whether its options ask for
    # untracked files.
    # 'local' isn't POSIX, but zsh, bash, dash and busybox ash all have it,
    # and without it these would clobber the interactive shell's variables.
    # shellcheck disable=SC3043
    local arg cmd='' skip='' untracked=''
    for arg in "$@"; do
        if [ -n "$skip" ]; then skip=; continue; fi
        if [ -z "$cmd" ]; then
            # Global options, and the separate value some of them take.
            case $arg in
                -C|-c|--git-dir|--work-tree|--namespace|--config-env) skip=1 ;;
                -*) ;;
                *) cmd=$arg ;;
            esac
            continue
        fi
        # Subcommand options, for the stash check below: -u and -a, also
        # bundled (-ku), and --all/--include-untracked or any abbreviation.
        # In a bundle, whatever follows m is the message (-mfix).
        case $arg in
            --) break ;;
            -m|--message) skip=1 ;;
            --a*|--i*) untracked=1 ;;
            --*) ;;
            -*) case ${arg%%m*} in *[ua]*) untracked=1 ;; esac ;;
        esac
    done
    # Refuse clean, run directly or through a git alias.
    case " $cmd $(git --git-dir="$HOME/.dotfiles/" config --get "alias.$cmd" 2>/dev/null) " in
        *" clean "*)
            echo "dotfiles: refusing to run clean (work tree is \$HOME)" >&2
            return 1 ;;
    esac
    if [ "$cmd" = stash ] && [ -n "$untracked" ]; then
        echo "dotfiles: refusing stash -u/-a (would stash and delete untracked files in \$HOME)" >&2
        return 1
    fi
    git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" "$@"
}
