# vi: set ft=zsh:

if (( $+commands[chromium] )); then
  export PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true
  export PUPPETEER_EXECUTABLE_PATH="${commands[chromium]}"
fi
