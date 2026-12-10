#!/bin/bash
set -euo pipefail

# Install OmniVoice as a self-contained venv for the macOS .app bundle.
# Usage: ./scripts/install-macos.sh [--cuda]
#
# Creates ~/.local/share/OmniVoice/.venv (or $OMNIVOICE_HOME) and installs
# torch (CPU by default, CUDA on Linux/Windows only — macOS uses MPS via
# the default torch wheel) plus omnivoice.

APP_NAME="OmniVoice"
INSTALL_ROOT="${OMNIVOICE_HOME:-$HOME/Library/Application Support/$APP_NAME}"
VENV="$INSTALL_ROOT/.venv"
USE_CUDA=0

while [ $# -gt 0 ]; do
  case "$1" in
    --cuda) USE_CUDA=1; shift ;;
    *) echo "Unknown arg: $1" >&2; exit 2 ;;
  esac
done

echo "==> Installing $APP_NAME to $INSTALL_ROOT"

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 not found. Install from https://python.org or run: brew install python" >&2
  exit 1
fi

mkdir -p "$INSTALL_ROOT"

if [ ! -x "$VENV/bin/python" ]; then
  echo "==> Creating virtualenv"
  python3 -m venv "$VENV"
fi

PY="$VENV/bin/python"
"$PY" -m pip install --upgrade pip

echo "==> Installing torch + torchaudio (CPU; macOS uses MPS)"
"$PY" -m pip install torch torchaudio

echo "==> Installing omnivoice"
"$PY" -m pip install omnivoice

echo "==> Done. Launch with:"
echo "    $VENV/bin/python -m omnivoice.cli.demo"

