#!/usr/bin/env bash
set -euo pipefail

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

tmux_option() {
  local option="$1"
  local default="$2"
  local value

  value="$(tmux show-option -gqv "$option")"
  if [ -z "$value" ]; then
    echo "$default"
  else
    echo "$value"
  fi
}

key="$(tmux_option "@transcribe-key" "F12")"
key_table="$(tmux_option "@transcribe-key-table" "root")"
mode="$(tmux_option "@transcribe-mode" "toggle")"

if [ "$key_table" = "root" ]; then
  tmux bind-key -n "$key" run-shell -b "$CURRENT_DIR/bin/tmux-transcribe $mode"
else
  tmux bind-key -T "$key_table" "$key" run-shell -b "$CURRENT_DIR/bin/tmux-transcribe $mode"
fi
