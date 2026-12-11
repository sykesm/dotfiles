# vi: set ft=zsh:

if [[ "$(uname)" == *"Darwin"* ]]; then
  export HOMEBREW_CASK_OPTS="--appdir=/Applications"
  export HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS=1
fi
