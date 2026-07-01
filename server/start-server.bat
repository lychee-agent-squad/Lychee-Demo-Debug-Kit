@echo off
rem 单独快速启动荔枝争运战裁判服务端（Windows）。
rem 适用场景：保持服务端常驻反复调试客户端；或让“用户自带客户端”对阵“我们的 demo”。
rem 启动后服务端在本窗口前台运行，等待两名玩家（红 1001 / 蓝 2002）连接：
rem   - 我方对照客户端：另开窗口执行  ..\demo\start.bat   2002 127.0.0.1 ^<端口^> demo-l1
rem   - 用户自己的客户端：连接 127.0.0.1:^<端口^>，以 playerId=1001 注册
rem 两名玩家都连上、对局结束后，回放与分数会写在本目录（server\）下。
rem 用法：  start-server.bat [端口] [随机种子] [地图文件]
rem   默认：端口 30000，种子 20260618，地图 map_config.json
setlocal

set "SERVER_DIR=%~dp0"
if "%SERVER_DIR:~-1%"=="\" set "SERVER_DIR=%SERVER_DIR:~0,-1%"

set "PORT=30000"
if not "%~1"=="" set "PORT=%~1"

set "SEED=20260618"
if not "%~2"=="" set "SEED=%~2"

if "%ROUND_TIMEOUT_MS%"=="" set "ROUND_TIMEOUT_MS=100"
if "%MATCH_ID%"=="" set "MATCH_ID=local-debug-l1"

set "SERVER_JAR=%SERVER_DIR%\Lychee-Arena-Server-1.0.0-SNAPSHOT.jar"
set "MAP_FILE=%SERVER_DIR%\map_config.json"
if "%~3"=="" goto map_ready
set "MAP_FILE=%~3"
if exist "%MAP_FILE%" goto map_ready
set "MAP_FILE=%SERVER_DIR%\%~3"
:map_ready

where java >nul 2>nul
if errorlevel 1 (
  echo [ERROR] 找不到 java，请安装 JDK 21+ 并加入 PATH。
  pause
  exit /b 1
)
for /f "tokens=3" %%V in ('java -version 2^>^&1 ^| findstr /i "version"') do set "JAVA_VERSION=%%~V"
for /f "tokens=1 delims=." %%M in ("%JAVA_VERSION%") do set "JAVA_MAJOR=%%M"
if "%JAVA_MAJOR%"=="1" (
  for /f "tokens=2 delims=." %%M in ("%JAVA_VERSION%") do set "JAVA_MAJOR=%%M"
)
if "%JAVA_MAJOR%"=="" (
  echo [ERROR] 无法识别 Java 版本，请安装 JDK 21+。
  pause
  exit /b 1
)
if %JAVA_MAJOR% LSS 21 (
  echo [ERROR] 需要 JDK 21+，当前为 %JAVA_VERSION%。
  pause
  exit /b 1
)

if not exist "%SERVER_JAR%" (
  echo [ERROR] 缺少服务端 jar："%SERVER_JAR%"
  pause
  exit /b 1
)
if not exist "%MAP_FILE%" (
  echo [ERROR] 缺少地图文件："%MAP_FILE%"
  pause
  exit /b 1
)

del /q "%SERVER_DIR%\replay.txt" "%SERVER_DIR%\debug_replay.txt" "%SERVER_DIR%\client_debug.txt" "%SERVER_DIR%\data.csv" "%SERVER_DIR%\log.txt" 2>nul

echo 启动裁判服务端：127.0.0.1:%PORT%
echo   输出目录："%SERVER_DIR%"
echo   随机种子：%SEED%
echo   地图："%MAP_FILE%"
echo   红方 playerId=1001  蓝方 playerId=2002
echo.
echo 请在另外的窗口连入两名玩家，例如：
echo   "%SERVER_DIR%\..\demo\start.bat"   2002 127.0.0.1 %PORT% demo-l1
echo   "%SERVER_DIR%\..\client\start.bat" 1001 127.0.0.1 %PORT% client-l1
echo （把上面的 client 换成你自己的客户端即可，只要连 127.0.0.1:%PORT% 并以 playerId=1001 注册。）
echo.
echo 关闭本窗口或按 Ctrl+C 可停止服务端。对局结束后，回放/分数在本目录生成。
echo.

cd /d "%SERVER_DIR%"
java -jar "%SERVER_JAR%" --mode client-debug --debug-visibility full --debug-replay true --seed %SEED% --match-id %MATCH_ID% --camp-policy fixed --red-player-id 1001 --blue-player-id 2002 -p %PORT% -m "%MAP_FILE%" -r "%SERVER_DIR%" -a %ROUND_TIMEOUT_MS% -c 30000 -d 30000

endlocal
