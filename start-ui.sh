#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UI_BUILD="$(find "$ROOT/ui/Builds" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | head -n 1 || true)"

if [[ -z "$UI_BUILD" ]]; then
  echo "[ERROR] No extracted UI build found under $ROOT/ui/Builds" >&2
  exit 1
fi

DATA_FILE="$(find "$UI_BUILD/Build" -maxdepth 1 -type f -name '*.data.unityweb' | sort | head -n 1 || true)"
if [[ -z "$DATA_FILE" ]]; then
  echo "[ERROR] Missing Unity WebGL data file under $UI_BUILD/Build" >&2
  exit 1
fi

DATA_SIZE="$(wc -c < "$DATA_FILE" | tr -d ' ')"
if [[ "$DATA_SIZE" -lt 100000000 ]]; then
  echo "[ERROR] Unity WebGL data file looks incomplete: $DATA_FILE ($DATA_SIZE bytes)." >&2
  echo "If this repo was cloned from GitHub, install Git LFS and run: git lfs pull" >&2
  exit 1
fi

if [[ -f "$ROOT/server/replay.txt" && -d "$UI_BUILD/StreamingAssets" ]]; then
  cp "$ROOT/server/replay.txt" "$UI_BUILD/StreamingAssets/replay.txt"
  cp "$ROOT/server/replay.txt" "$UI_BUILD/StreamingAssets/reply.txt"
fi

exec "$UI_BUILD/start.sh"
