# Linux/Mac 补充包说明

本补充包是 Windows 调测包的 Linux/macOS 补充文件。把补充包解压到主包的 `调测` 文件夹下即可。

解压后，`调测` 文件夹下应能看到 `test.sh`、`server`、`client`、`demo`、`ui` 这几项。不要把外层 `Linux-Mac补充包` 文件夹再套进 `调测` 里。

进入 `调测` 目录后运行：

```bash
./test.sh
```

`test.sh` 会自动识别当前系统：

- Linux x86_64 使用 Linux 版原生二进制。
- macOS Apple Silicon 使用 `*-macos-arm64` 版原生二进制。

常用命令：

```bash
./test.sh                         # 端到端调测，结束后自动打开回放 UI
NO_UI=1 ./test.sh                 # 只跑对局，不自动打开 UI
ROUND_TIMEOUT_MS=50 ./test.sh     # 加速调测
./server/start-server.sh          # 只启动服务端
./ui/start-ui.sh                  # 只启动回放 UI
```

说明：

- `client` 和 `demo` 只补齐 Linux/macOS 启动脚本和原生二进制，业务逻辑不变。
- UI 启动时会自动查找 `ui/LycheeReplay_WebGL_*` 目录，并优先播放最近生成的 `server/replay.txt`。
- 如果提示没有执行权限，先运行 `chmod +x test.sh server/start-server.sh client/start.sh demo/start.sh ui/start-ui.sh`。
