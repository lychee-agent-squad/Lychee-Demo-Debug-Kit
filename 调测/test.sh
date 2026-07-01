#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVER_DIR="$ROOT/server"
CLIENT_DIR="$ROOT/client"
DEMO_DIR="$ROOT/demo"

PORT="${1:-30000}"
SEED="${2:-20260618}"
MAP_ARG="${3:-map_config.json}"
ROUND_TIMEOUT_MS="${ROUND_TIMEOUT_MS:-500}"
WAIT_TIMEOUT_SEC="${WAIT_TIMEOUT_SEC:-900}"
MATCH_ID="local-debug-l1"
JAVA_BIN="${JAVA_BIN:-java}"

# 按当前系统选原生服务端二进制（Mac arm64 用 macos 版，其余用 Linux x86-64 ELF）
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64|Darwin-aarch64) SERVER_BIN="$SERVER_DIR/lychee-arena-server-macos-arm64" ;;
  *)                           SERVER_BIN="$SERVER_DIR/lychee-arena-server" ;;
esac
if [[ "$MAP_ARG" = /* ]]; then
  MAP_FILE="$MAP_ARG"
else
  MAP_FILE="$SERVER_DIR/$MAP_ARG"
fi

require_file() {
  if [[ ! -f "$1" ]]; then
    echo "[ERROR] Missing required file: $1" >&2
    exit 1
  fi
}

sync_replay_to_ui() {
  local replay="$SERVER_DIR/replay.txt"
  [[ -f "$replay" ]] || return 0
  local ui_build
  ui_build="$(find "$ROOT/ui" -mindepth 1 -maxdepth 1 -type d -name 'LycheeReplay_WebGL_*' 2>/dev/null | sort | head -n 1 || true)"
  [[ -n "$ui_build" && -d "$ui_build/StreamingAssets" ]] || return 0
  cp "$replay" "$ui_build/StreamingAssets/replay.txt"
  cp "$replay" "$ui_build/StreamingAssets/reply.txt"
  echo "Synced replay to UI StreamingAssets: $ui_build/StreamingAssets/replay.txt"
}

cleanup() {
  local code=$?
  if [[ $code -ne 0 ]]; then
    [[ -n "${SERVER_PID:-}" ]] && kill "$SERVER_PID" 2>/dev/null || true
    [[ -n "${CLIENT_PID:-}" ]] && kill "$CLIENT_PID" 2>/dev/null || true
    [[ -n "${DEMO_PID:-}" ]] && kill "$DEMO_PID" 2>/dev/null || true
  fi
  return "$code"
}
trap cleanup EXIT

check_java() {
  command -v "$JAVA_BIN" >/dev/null 2>&1 || {
    echo "[ERROR] Java is not available: $JAVA_BIN" >&2
    echo "Set JAVA_BIN=/path/to/java or install JDK 21+ in PATH." >&2
    exit 1
  }
  local version_line major
  version_line="$("$JAVA_BIN" -version 2>&1 | head -n 1)"
  major="$(printf '%s\n' "$version_line" | sed -E 's/.*version "([0-9]+).*/\1/')"
  if [[ ! "$major" =~ ^[0-9]+$ || "$major" -lt 21 ]]; then
    echo "[ERROR] JDK 21+ is required. Current java: $version_line" >&2
    echo "Set JAVA_BIN=/path/to/java or install JDK 21+ in PATH." >&2
    exit 1
  fi
}

check_java
export JAVA_BIN

require_file "$SERVER_BIN"
require_file "$MAP_FILE"
require_file "$CLIENT_DIR/start.sh"
require_file "$DEMO_DIR/start.sh"

rm -f \
  "$SERVER_DIR/replay.txt" \
  "$SERVER_DIR/debug_replay.txt" \
  "$SERVER_DIR/client_debug.txt" \
  "$SERVER_DIR/data.csv" \
  "$SERVER_DIR/log.txt" \
  "$SERVER_DIR/server.stdout.log" \
  "$SERVER_DIR/server.stderr.log" \
  "$SERVER_DIR/client.stdout.log" \
  "$SERVER_DIR/client.stderr.log" \
  "$SERVER_DIR/demo.stdout.log" \
  "$SERVER_DIR/demo.stderr.log"

echo "[1/3] Starting Lychee Arena Server on 127.0.0.1:$PORT"
echo "      Output directory: $SERVER_DIR"
echo "      Seed: $SEED"
echo "      Map: $MAP_FILE"
(
  cd "$SERVER_DIR"
  "$SERVER_BIN" \
    --mode client-debug \
    --debug-visibility full \
    --debug-replay true \
    --seed "$SEED" \
    --match-id "$MATCH_ID" \
    -p "$PORT" \
    -m "$MAP_FILE" \
    -r "$SERVER_DIR" \
    -a "$ROUND_TIMEOUT_MS" \
    -c 30000 \
    -d 30000 >"$SERVER_DIR/server.stdout.log" 2>"$SERVER_DIR/server.stderr.log"
) &
SERVER_PID=$!

sleep 3

echo "[2/3] Starting client player 1001"
"$CLIENT_DIR/start.sh" 1001 127.0.0.1 "$PORT" client-l1 >"$SERVER_DIR/client.stdout.log" 2>"$SERVER_DIR/client.stderr.log" &
CLIENT_PID=$!

sleep 1

echo "[3/3] Starting demo player 2002"
"$DEMO_DIR/start.sh" 2002 127.0.0.1 "$PORT" demo-l1 >"$SERVER_DIR/demo.stdout.log" 2>"$SERVER_DIR/demo.stderr.log" &
DEMO_PID=$!

echo
echo "Waiting for match result. This finishes when server/data.csv is generated."
echo "To change speed, set ROUND_TIMEOUT_MS before running this script."

waited=0
while [[ ! -f "$SERVER_DIR/data.csv" ]]; do
  if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    echo "[ERROR] Server exited before server/data.csv was generated." >&2
    echo "Check $SERVER_DIR/log.txt and $SERVER_DIR/server.stderr.log" >&2
    exit 1
  fi
  sleep 2
  waited=$((waited + 2))
  if (( waited >= WAIT_TIMEOUT_SEC )); then
    echo "[ERROR] Timed out before server/data.csv was generated." >&2
    echo "Check $SERVER_DIR/log.txt and the client/demo logs in $SERVER_DIR." >&2
    exit 1
  fi
done

wait "$SERVER_PID" || true
wait "$CLIENT_PID" || true
wait "$DEMO_PID" || true

if [[ ! -s "$SERVER_DIR/data.csv" || "$(wc -l < "$SERVER_DIR/data.csv" | tr -d ' ')" -lt 2 ]]; then
  echo "[ERROR] Match finished without player score rows in server/data.csv." >&2
  echo "Check $SERVER_DIR/log.txt, $SERVER_DIR/client.stderr.log and $SERVER_DIR/demo.stderr.log." >&2
  exit 1
fi

sync_replay_to_ui

echo
echo "Match finished."
echo "Outputs:"
echo "  $SERVER_DIR/replay.txt"
echo "  $SERVER_DIR/debug_replay.txt"
echo "  $SERVER_DIR/client_debug.txt"
echo "  $SERVER_DIR/data.csv"
echo "  $SERVER_DIR/log.txt"
echo
echo "Score file:"
cat "$SERVER_DIR/data.csv"

if [[ "${NO_UI:-0}" == "1" ]]; then
  echo
  echo "NO_UI=1 set; skipping replay UI. Start it later with: ./ui/start-ui.sh"
else
  echo
  echo "[UI] 拉起回放 UI 播放本局回放（设 NO_UI=1 可跳过）..."
  "$ROOT/ui/start-ui.sh" || echo "[WARN] UI 启动失败，可稍后手动运行 ./ui/start-ui.sh"
fi
