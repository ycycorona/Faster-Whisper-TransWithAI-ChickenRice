#!/usr/bin/env bash
set -euo pipefail

# Simple GPU entrypoint for Ubuntu. Mirrors the Windows BAT defaults.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [ "$#" -eq 0 ]; then
  echo "Usage: $0 <file_or_dir> [more paths] [--extra infer.py args]" >&2
fi

PYTHON=${PYTHON:-python3}
AUDIO_SUFFIXES=${AUDIO_SUFFIXES:-mp3,wav,flac,m4a,aac,ogg,wma,mp4,mkv,avi,mov,webm,flv,wmv}
SUB_FORMATS=${SUB_FORMATS:-srt,vtt,lrc}
DEVICE=${DEVICE:-cuda}
COMPUTE_TYPE=${COMPUTE_TYPE:-auto}
OUTPUT_DIR=${OUTPUT_DIR:-}
ENABLE_BATCHING=${ENABLE_BATCHING:-0}
MAX_BATCH_SIZE=${MAX_BATCH_SIZE:-8}

ARGS=(
  "--audio_suffixes=${AUDIO_SUFFIXES}"
  "--sub_formats=${SUB_FORMATS}"
  "--device=${DEVICE}"
  "--compute_type=${COMPUTE_TYPE}"
)

if [ -n "$OUTPUT_DIR" ]; then
  ARGS+=("--output_dir=${OUTPUT_DIR}")
fi

if [ "$ENABLE_BATCHING" = "1" ] || [ "$ENABLE_BATCHING" = "true" ]; then
  ARGS+=("--enable_batching" "--max_batch_size=${MAX_BATCH_SIZE}")
fi

exec "$PYTHON" infer.py "${ARGS[@]}" "$@"
