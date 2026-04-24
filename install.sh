#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMUX_CONF="${TMUX_TRANSCRIBE_TMUX_CONF:-$HOME/.tmux.conf}"
PLUGIN_LINE="run-shell $ROOT/tmux-transcribe.tmux"

chmod +x "$ROOT/tmux-transcribe.tmux" \
  "$ROOT/bin/tmux-transcribe" \
  "$ROOT/scripts/transcribe-openai.sh"

touch "$TMUX_CONF"

if grep -Fqx "$PLUGIN_LINE" "$TMUX_CONF"; then
  echo "tmux-transcribe is already listed in $TMUX_CONF"
else
  tmp_file="$(mktemp)"
  inserted=0

  while IFS= read -r line; do
    if [ "$inserted" -eq 0 ] && printf '%s\n' "$line" | grep -Eq "^[[:space:]]*run(-shell)?[[:space:]]+(-b[[:space:]]+)?['\"]?~/.tmux/plugins/tpm/tpm"; then
      printf '\n# tmux-transcribe\n%s\n' "$PLUGIN_LINE" >>"$tmp_file"
      inserted=1
    fi

    printf '%s\n' "$line" >>"$tmp_file"
  done <"$TMUX_CONF"

  if [ "$inserted" -eq 0 ]; then
    printf '\n# tmux-transcribe\n%s\n' "$PLUGIN_LINE" >>"$tmp_file"
  fi

  mv "$tmp_file" "$TMUX_CONF"
  echo "Added tmux-transcribe to $TMUX_CONF"
fi

if command -v tmux >/dev/null 2>&1 && tmux info >/dev/null 2>&1; then
  tmux source-file "$TMUX_CONF"
  echo "Reloaded tmux configuration."
else
  echo "tmux server is not running; the plugin will load when tmux starts."
fi

echo "Default binding: F12"
