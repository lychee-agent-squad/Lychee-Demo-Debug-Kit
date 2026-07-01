一骑红尘：荔枝争运战 WebGL 构建包使用说明
==============================

不要直接双击 index.html，也不要只拷贝 Build 目录。请把整个文件夹原样放到黄区服务器或用本地 HTTP 服务打开。

目录必须包含：
- index.html
- Build/
- StreamingAssets/
- TemplateData/

推荐访问方式：
- 打开回放：http://服务器地址/本目录/index.html
- 指定外部回放：http://服务器地址:9091/litchi_delivery_replay/?path=/data/results/game/replay/serve/replay.txt
- 指定包内示例：http://服务器地址:9091/litchi_delivery_replay/?path=/StreamingAssets/Tournament/map1.txt
- 指定地图：http://服务器地址:9091/litchi_delivery_replay/?map=map_1
- 地图选择页：http://服务器地址:9091/litchi_delivery_replay/?map=select
- 指定地图 + 外部回放：http://服务器地址:9091/litchi_delivery_replay/?map=map_1&path=/data/results/game/replay/serve/replay.txt

离线使用：
- 本包已包含 Build、StreamingAssets、UITheme、Video、默认 replay.txt，不需要访问外网。
- 默认地址 http://127.0.0.1:9091/litchi_delivery_replay/ 读取包内 StreamingAssets/replay.txt。
- ?path=/data/results/.../replay.txt 读取的是 Linux 本机磁盘上的 /data 路径，不是外网请求。
- 只有 ?path=http://... 才需要机器能访问对应 HTTP 地址；离线机器不要用 http://... 形式。

本机临时测试：
- Linux：执行 ./start.sh；默认端口 9091，访问路径前缀 /litchi_delivery_replay/，HOST=0.0.0.0，NO_OPEN=1 可只启动不打开浏览器。
- Windows：双击 start.bat 或 start_local_server.bat；脚本会优先使用 PowerShell 内置服务器。

常见卡住原因：
- 双击 index.html：浏览器会阻止 StreamingAssets 文本读取，回放无法启动。
- 只上传 Build/：缺少 StreamingAssets/Tournament/map1.txt，Unity 能开但车队/镜头不会推进。
- 黄区服务器缓存旧包：地址可加 ?v=日期，或清掉浏览器缓存后重试。
- 机器性能不足：首次加载约 500MB WebGL 资源，内存不足时可能加载很久或浏览器终止页面。

画质参数：
- 默认：跟随屏幕 DPI，最高 DPR 2，比旧包强制 DPR 1 更清晰。
- 4K/UHD 验收：地址后加 ?quality=4k；如果已有 ?path=...，则追加 &quality=4k；也可显式加 ?dpr=2 或 ?dpr=3。
- 性能优先：地址后加 ?quality=performance 或 ?dpr=1。远程桌面/低配 Linux 机器优先用这个。

地图切换说明：
- 当前包默认包含 demo、map_1、select；只有打进 Build Settings 的地图才能通过 ?map=... 加载。
- 后续多图要先生成 Map_map2/Map_map3 等场景，把场景加入构建，再访问 ?map=map_2、?map=map_3。

本包 Build Settings 场景：
Assets/Scenes/GeneratedMaps/Map_medium.unity
Assets/Scenes/GeneratedMaps/LycheeReplayDemo.unity
Assets/Scenes/GeneratedMaps/Map_map2.unity
Assets/Scenes/GeneratedMaps/Map_map3.unity
Assets/Scenes/GeneratedMaps/Map_map4.unity
Assets/Scenes/GeneratedMaps/LycheeMapSelect.unity
