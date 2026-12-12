# vi: set ft=zsh:

# Soft limit of 8192 open files, or the hard limit if that's lower
ulimit -Sn 8192 2>/dev/null || ulimit -Sn hard 2>/dev/null || true
