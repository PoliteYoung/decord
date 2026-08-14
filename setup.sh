#!/usr/bin/env bash
# Build Decord 0.6.0 against the active pt210 environment and system/Conda FFmpeg.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PYTHON_BIN="${PYTHON_BIN:-${PYTHON:-$(command -v python)}}"
BUILD_DIR="${DECORD_BUILD_DIR:-$ROOT/build}"
"$PYTHON_BIN" - <<'PY'
import sys, torch
assert sys.version_info[:2] == (3, 11), sys.version
assert torch.__version__ == '2.10.0+cu128', torch.__version__
assert torch.version.cuda == '12.8', torch.version.cuda
PY
git -C "$ROOT" submodule update --init --recursive
cmake -S "$ROOT" -B "$BUILD_DIR" -DUSE_CUDA="${DECORD_USE_CUDA:-OFF}" -DCMAKE_BUILD_TYPE=Release
cmake --build "$BUILD_DIR" -j"${MAX_JOBS:-4}"
"$PYTHON_BIN" -m pip install --no-deps --no-build-isolation -e "$ROOT/python"
DECORD_LIBRARY_PATH="$BUILD_DIR" "$PYTHON_BIN" - <<'PY'
import decord
print('decord:', decord.__version__)
PY
