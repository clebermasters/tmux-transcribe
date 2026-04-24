#!/usr/bin/env bash
set -euo pipefail

audio_file="${1:-}"
model="${OPENAI_TRANSCRIBE_MODEL:-gpt-4o-mini-transcribe}"
language="${OPENAI_TRANSCRIBE_LANGUAGE:-}"
prompt="${OPENAI_TRANSCRIBE_PROMPT:-}"
base_url="${OPENAI_BASE_URL:-https://api.openai.com/v1}"

load_tmux_env() {
  local line

  if [ -n "${OPENAI_API_KEY:-}" ] || ! command -v tmux >/dev/null 2>&1; then
    return
  fi

  line="$(tmux show-environment -g OPENAI_API_KEY 2>/dev/null || true)"
  case "$line" in
    OPENAI_API_KEY=*)
      export OPENAI_API_KEY="${line#OPENAI_API_KEY=}"
      ;;
  esac
}

if [ -z "$audio_file" ] || [ ! -f "$audio_file" ]; then
  echo "usage: transcribe-openai.sh <audio-file>" >&2
  exit 2
fi

load_tmux_env

if [ -z "${OPENAI_API_KEY:-}" ]; then
  echo "OPENAI_API_KEY is required" >&2
  exit 1
fi

args=(
  -sS
  "$base_url/audio/transcriptions"
  -H "Authorization: Bearer $OPENAI_API_KEY"
  -F "file=@$audio_file"
  -F "model=$model"
  -F "response_format=text"
)

if [ -n "$language" ]; then
  args+=(-F "language=$language")
fi

if [ -n "$prompt" ]; then
  args+=(-F "prompt=$prompt")
fi

curl "${args[@]}"
