# tmux-transcribe

Push-to-talk transcription for tmux. Press a tmux binding once to start recording, press it again to stop, transcribe with OpenAI, and paste the result into the active pane.

The default model is `gpt-4o-mini-transcribe`. You can switch to `gpt-4o-transcribe` or `whisper-1` with `OPENAI_TRANSCRIBE_MODEL`.

## Requirements

- `tmux`
- `curl`
- `sox` with the `rec` command
- `OPENAI_API_KEY`

Install `sox`:

```bash
# Ubuntu/Debian
sudo apt-get install sox

# macOS
brew install sox
```

## Install

### TPM

If you use [TPM](https://github.com/tmux-plugins/tpm), add this to `~/.tmux.conf`:

```tmux
set -g @plugin 'clebermasters/tmux-transcribe'
```

Then press `prefix + I` to install plugins.

### Manual

Clone or place this repo somewhere stable, then run:

```bash
./install.sh
```

Or add this to `~/.tmux.conf` yourself, replacing the path with wherever you cloned the repo:

```tmux
run-shell ~/.tmux/plugins/tmux-transcribe/tmux-transcribe.tmux
```

Reload tmux:

```bash
tmux source-file ~/.tmux.conf
```

## Usage

Default binding:

```text
F12
```

Press once to start recording. Press again to stop, transcribe, and paste the text into the current pane.

Set your API key before starting tmux, or export it from your shell profile:

```bash
export OPENAI_API_KEY="..."
```

For an already-running tmux server, also update tmux's environment:

```bash
tmux set-environment -g OPENAI_API_KEY "$OPENAI_API_KEY"
```

## Configuration

Change the tmux key:

```tmux
set -g @transcribe-key V
```

Use a direct key without the tmux prefix:

```tmux
set -g @transcribe-key F12
set -g @transcribe-key-table root
```

Automatically press Enter after pasting:

```tmux
set -g @transcribe-submit on
```

Use a different OpenAI transcription model:

```bash
export OPENAI_TRANSCRIBE_MODEL="gpt-4o-transcribe"
```

Force a language hint:

```bash
export OPENAI_TRANSCRIBE_LANGUAGE="en"
```

Add a transcription prompt for domain words:

```bash
export OPENAI_TRANSCRIBE_PROMPT="Technical dictation about tmux, shell commands, and OpenAI APIs."
```

Use a custom recorder command. It must write to the file path shown below:

```tmux
set -g @transcribe-record-command 'rec -q -r 16000 -c 1 "$HOME/.local/state/tmux-transcribe/input.wav"'
```

## Notes

OpenAI's speech-to-text API supports `gpt-4o-transcribe`, `gpt-4o-mini-transcribe`, `gpt-4o-transcribe-diarize`, and `whisper-1` on the transcription endpoint. File uploads are limited to 25 MB and common audio formats such as `wav`, `mp3`, `m4a`, and `webm` are supported.
