#!/usr/bin/env bash
# 单独快速启动荔枝争运战裁判服务端（Linux，原生 ELF 二进制，无需 Java）。
# 适用场景：保持服务端常驻，自己反复重启客户端来调试；或让“用户自带客户端”对阵“我们的 demo”。
# 启动后服务端在前台运行，等待两名玩家（红 1001 / 蓝 2002）连接：
#   - 我方对照客户端：在另一个终端执行  ../demo/start.sh   2002 127.0.0.1 <端口> demo-l1
#   - 用户自己的客户端：连接 127.0.0.1:<端口>，以 playerId=1001 注册即可
#     （也可直接用 ../client/start.sh 1001 127.0.0.1 <端口> client-l1）
# 两名玩家都连上、对局结束后，回放与分数会写在本目录（server/）下。
# 用法：  ./start-server.sh [端口] [随机种子] [地图文件]
#   默认：端口 30000，种子 20260618，地图 map_config.json
set -euo pipefail

SERVER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PORT="${1:-30000}"
SEED="${2:-20260618}"
MAP_ARG="${3:-map_config.json}"
ROUND_TIMEOUT_MS="${ROUND_TIMEOUT_MS:-500}"
MATCH_ID="${MATCH_ID:-local-debug-l1}"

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

[[ -x "$SERVER_BIN" ]] || { echo "[ERROR] 缺少服务端二进制（Linux ELF）：$SERVER_BIN" >&2; exit 1; }
[[ -f "$MAP_FILE" ]]   || { echo "[ERROR] 缺少地图文件：$MAP_FILE" >&2; exit 1; }

# 清理上一局的输出，确保本局结果干净。
rm -f \
  "$SERVER_DIR/replay.txt" \
  "$SERVER_DIR/debug_replay.txt" \
  "$SERVER_DIR/client_debug.txt" \
  "$SERVER_DIR/data.csv" \
  "$SERVER_DIR/log.txt"

echo "启动裁判服务端：127.0.0.1:$PORT"
echo "  输出目录：$SERVER_DIR"
echo "  随机种子：$SEED"
echo "  地图：$MAP_FILE"
echo "  红方 playerId=1001  蓝方 playerId=2002"
echo
echo "请在另外的终端连入两名玩家，例如："
echo "  $SERVER_DIR/../demo/start.sh   2002 127.0.0.1 $PORT demo-l1"
echo "  $SERVER_DIR/../client/start.sh 1001 127.0.0.1 $PORT client-l1"
echo "（把上面的 client 换成你自己的客户端即可，只要连 127.0.0.1:$PORT 并以 playerId=1001 注册。）"
echo
echo "按 Ctrl+C 可停止服务端。对局结束后，回放/分数在本目录生成。"
echo

cd "$SERVER_DIR"
exec "$SERVER_BIN" \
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
  -d 30000
