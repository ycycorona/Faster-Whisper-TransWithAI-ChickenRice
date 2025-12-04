#!/usr/bin/env bash
set -euo pipefail

# Thin wrapper to run the Python model downloader from the repo root.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PYTHON=${PYTHON:-python3}
exec "$PYTHON" download_models.py "$@"
