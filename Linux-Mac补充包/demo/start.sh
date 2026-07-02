#!/usr/bin/env bash
# 启动官方 L1 demo 对照客户端（原生二进制，无需 Java）。玩家默认 2002。
# 用法：  ./start.sh [playerId] [host] [port] [playerName]
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PLAYER_ID="${1:-2002}"
BACKEND_HOST="${2:-127.0.0.1}"
BACKEND_PORT="${3:-30000}"
PLAYER_NAME="${4:-demo-l1}"

# 按当前系统选原生二进制。
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64|Linux-amd64)       BIN="$DIR/l1-demo" ;;
  Darwin-arm64|Darwin-aarch64) BIN="$DIR/l1-demo-macos-arm64" ;;
  *)
    echo "[ERROR] 当前补充包仅支持 Linux x86_64 和 macOS Apple Silicon: $(uname -s)-$(uname -m)" >&2
    exit 1
    ;;
esac
[[ -x "$BIN" ]] || { echo "[ERROR] 缺少 L1 demo 二进制：$BIN" >&2; exit 1; }

exec "$BIN" \
  --backend-host="$BACKEND_HOST" \
  --backend-port="$BACKEND_PORT" \
  --player-id="$PLAYER_ID" \
  --player-name="$PLAYER_NAME"
