#!/usr/bin/env bash
# 启动荔枝争运战 WebGL 回放 UI（Linux/macOS）。
# 本调测包已把 WebGL UI 预解压到 ui/ 下，本脚本只负责：
#   1. 若存在 server/replay.txt，则同步到构建包的 StreamingAssets/replay.txt，并兼容写入旧名 reply.txt；
#   2. 调用构建包自带的 start.sh 启动本地 HTTP 服务（python3，端口 9091）。
# 默认地址：http://127.0.0.1:9091/litchi_delivery_replay/
# 无桌面环境请用 NO_OPEN=1 ./start-ui.sh，只启动不打开浏览器。
set -euo pipefail

UI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$UI_DIR/.." && pwd)"

UI_BUILD="$(find "$UI_DIR" -mindepth 1 -maxdepth 1 -type d -name 'LycheeReplay_WebGL_*' 2>/dev/null | sort | head -n 1 || true)"
if [[ -z "$UI_BUILD" ]]; then
  echo "[ERROR] 没找到 UI 构建目录：$UI_DIR/LycheeReplay_WebGL_*/" >&2
  echo "        本调测包应已预解压。如果是从 GitHub 克隆，请确认 ui/ 下有构建目录，" >&2
  echo "        并已安装 Git LFS 后执行：git lfs pull" >&2
  exit 1
fi

DATA_FILE="$(find "$UI_BUILD/Build" -maxdepth 1 -type f -name '*.data.unityweb' | sort | head -n 1 || true)"
if [[ -z "$DATA_FILE" ]]; then
  echo "[ERROR] 构建包缺少 Unity WebGL 数据文件：$UI_BUILD/Build/*.data.unityweb" >&2
  exit 1
fi
DATA_SIZE="$(wc -c < "$DATA_FILE" | tr -d ' ')"
if [[ "$DATA_SIZE" -lt 100000000 ]]; then
  echo "[ERROR] Unity WebGL 数据文件不完整：$DATA_FILE（$DATA_SIZE 字节）。" >&2
  echo "        如果是从 GitHub 克隆，请安装 Git LFS 并执行：git lfs pull" >&2
  exit 1
fi

# 把最近一局的回放同步进构建包，UI 默认就播放它。
if [[ -f "$ROOT/server/replay.txt" && -d "$UI_BUILD/StreamingAssets" ]]; then
  cp "$ROOT/server/replay.txt" "$UI_BUILD/StreamingAssets/replay.txt"
  cp "$ROOT/server/replay.txt" "$UI_BUILD/StreamingAssets/reply.txt"
  echo "已同步最新回放：$ROOT/server/replay.txt -> $UI_BUILD/StreamingAssets/replay.txt（并兼容写入 reply.txt）"
else
  echo "未发现 server/replay.txt，将播放构建包自带的示例回放。先跑一局对战即可生成回放。"
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "[ERROR] 需要 python3 来启动本地 HTTP 服务。" >&2
  exit 1
fi

echo "启动 UI 本地服务（端口 9091）……"
exec "$UI_BUILD/start.sh"
