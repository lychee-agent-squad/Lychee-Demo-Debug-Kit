#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PLAYER_ID="${1:-1001}"
BACKEND_HOST="${2:-127.0.0.1}"
BACKEND_PORT="${3:-30000}"
PLAYER_NAME="${4:-client-l1}"
JAR="$DIR/l1-starter-blocker-1.0.0-SNAPSHOT.jar"
JAVA_BIN="${JAVA_BIN:-java}"

check_java() {
  command -v "$JAVA_BIN" >/dev/null 2>&1 || {
    echo "[ERROR] Java is not available: $JAVA_BIN" >&2
    exit 1
  }
  local version_line major
  version_line="$("$JAVA_BIN" -version 2>&1 | head -n 1)"
  major="$(printf '%s\n' "$version_line" | sed -E 's/.*version "([0-9]+).*/\1/')"
  if [[ ! "$major" =~ ^[0-9]+$ || "$major" -lt 21 ]]; then
    echo "[ERROR] JDK 21+ is required. Current java: $version_line" >&2
    exit 1
  fi
}

if [[ ! -f "$JAR" ]]; then
  echo "[ERROR] Missing L1 demo jar: $JAR" >&2
  exit 1
fi

check_java

exec "$JAVA_BIN" -jar "$JAR" \
  --backend-host="$BACKEND_HOST" \
  --backend-port="$BACKEND_PORT" \
  --player-id="$PLAYER_ID" \
  --player-name="$PLAYER_NAME"
