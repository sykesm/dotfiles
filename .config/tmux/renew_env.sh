#!/usr/bin/env bash

set -eu

pane_fmt="#{pane_id} #{pane_in_mode} #{pane_input_off} #{pane_dead} #{pane_current_command}"
tmux list-panes -s -F "$pane_fmt" | awk '
  $2 == 0 && $3 == 0 && $4 == 0 && $5 ~ /(bash|zsh|ksh|fish)/ { print $1 }
' | while read -r pane_id; do
  # clear any partially typed input (C-e then C-u, since zsh's C-u only kills
  # back to the cursor), then renew environment variables according to the
  # update-environment tmux option; the leading space keeps the command out
  # of shell history (zsh histignorespace); also clear screen
  tmux send-keys -t "$pane_id" 'C-e' 'C-u' ' eval "$(tmux show-env -s)"' 'Enter' 'C-l'
done;