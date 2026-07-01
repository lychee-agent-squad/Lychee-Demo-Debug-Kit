@echo off
chcp 65001 >nul
rem Start the Lychee Arena referee server on its own (Windows, native exe, no Java needed).
rem Use it to keep the server running while you repeatedly restart your client,
rem or to run "your own client" against "our demo".
rem The server runs in the foreground of this window and waits for two players (1001 / 2002):
rem   - our reference client: open another window and run  ..\demo\start.bat   2002 127.0.0.1 <port> demo-l1
rem   - your own client: connect to 127.0.0.1:<port> and register as playerId=1001
rem Once both players connect and the match ends, replay and score are written under this folder (server\).
rem Usage:  start-server.bat [port] [seed]
rem   Defaults: port 30000, seed 20260618 (map uses the server's built-in official map, no need to specify)
setlocal

set "SERVER_DIR=%~dp0"
if "%SERVER_DIR:~-1%"=="\" set "SERVER_DIR=%SERVER_DIR:~0,-1%"

set "PORT=30000"
if not "%~1"=="" set "PORT=%~1"

set "SEED=20260618"
if not "%~2"=="" set "SEED=%~2"

if "%ROUND_TIMEOUT_MS%"=="" set "ROUND_TIMEOUT_MS=500"
if "%MATCH_ID%"=="" set "MATCH_ID=local-debug-l1"

set "SERVER_EXE=%SERVER_DIR%\lychee-arena-server.exe"

if not exist "%SERVER_EXE%" (
  echo [ERROR] Missing server exe: "%SERVER_EXE%"
  pause
  exit /b 1
)

del /q "%SERVER_DIR%\replay.txt" "%SERVER_DIR%\debug_replay.txt" "%SERVER_DIR%\client_debug.txt" "%SERVER_DIR%\data.csv" "%SERVER_DIR%\log.txt" 2>nul

echo Starting referee server: 127.0.0.1:%PORT%
echo   Output directory: "%SERVER_DIR%"
echo   Seed: %SEED%
echo   Players 1001 / 2002, camps assigned randomly by the server
echo.
echo Connect two players from other windows, for example:
echo   "%SERVER_DIR%\..\demo\start.bat"   2002 127.0.0.1 %PORT% demo-l1
echo   "%SERVER_DIR%\..\client\start.bat" 1001 127.0.0.1 %PORT% client-l1
echo (Replace the client above with your own client; just connect to 127.0.0.1:%PORT% and register as playerId=1001.)
echo.
echo Close this window or press Ctrl+C to stop the server. Replay/score appear in this folder when the match ends.
echo.

cd /d "%SERVER_DIR%"
"%SERVER_EXE%" --mode client-debug --debug-visibility full --seed %SEED% --match-id %MATCH_ID% -p %PORT% -r . -a %ROUND_TIMEOUT_MS% -c 30000 -d 30000

endlocal
