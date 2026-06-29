@echo off
setlocal

set "ROOT=%~dp0"
set "SERVER_DIR=%ROOT%server"
set "CLIENT_DIR=%ROOT%client"
set "DEMO_DIR=%ROOT%demo"

set "PORT=30000"
if not "%~1"=="" set "PORT=%~1"

set "SEED=20260618"
if not "%~2"=="" set "SEED=%~2"

if "%ROUND_TIMEOUT_MS%"=="" set "ROUND_TIMEOUT_MS=100"
if "%WAIT_TIMEOUT_SEC%"=="" set "WAIT_TIMEOUT_SEC=900"

set "SERVER_JAR=%SERVER_DIR%\Lychee-Arena-Server-1.0.0-SNAPSHOT.jar"
set "MAP_FILE=%SERVER_DIR%\map_config.json"
if "%~3"=="" goto map_ready
set "MAP_FILE=%~3"
if exist "%MAP_FILE%" goto map_ready
set "MAP_FILE=%SERVER_DIR%\%~3"
:map_ready
set "MATCH_ID=local-debug-l1"

where java >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Java is not available. Please install JDK 21+ and make java available in PATH.
  goto fail
)

if not exist "%SERVER_JAR%" (
  echo [ERROR] Missing server jar: "%SERVER_JAR%"
  goto fail
)

if not exist "%MAP_FILE%" (
  echo [ERROR] Missing map file: "%MAP_FILE%"
  goto fail
)

if not exist "%CLIENT_DIR%\start.bat" (
  echo [ERROR] Missing client startup script: "%CLIENT_DIR%\start.bat"
  goto fail
)

if not exist "%DEMO_DIR%\start.bat" (
  echo [ERROR] Missing demo startup script: "%DEMO_DIR%\start.bat"
  goto fail
)

del /q "%SERVER_DIR%\replay.txt" "%SERVER_DIR%\debug_replay.txt" "%SERVER_DIR%\client_debug.txt" "%SERVER_DIR%\data.csv" "%SERVER_DIR%\log.txt" 2>nul

echo [1/3] Starting Lychee Arena Server on 127.0.0.1:%PORT%
echo       Output directory: "%SERVER_DIR%"
echo       Seed: %SEED%
echo       Map: "%MAP_FILE%"
start "lychee-server" /D "%SERVER_DIR%" cmd /c java -jar "%SERVER_JAR%" --mode client-debug --debug-visibility full --debug-replay true --seed %SEED% --match-id %MATCH_ID% --camp-policy fixed --red-player-id 1001 --blue-player-id 2002 -p %PORT% -m "%MAP_FILE%" -r "%SERVER_DIR%" -a %ROUND_TIMEOUT_MS% -c 30000 -d 30000

timeout /t 3 /nobreak >nul

echo [2/3] Starting client player 1001
start "client-1001" /D "%CLIENT_DIR%" cmd /c call "%CLIENT_DIR%\start.bat" 1001 127.0.0.1 %PORT% client-l1

timeout /t 1 /nobreak >nul

echo [3/3] Starting demo player 2002
start "demo-2002" /D "%DEMO_DIR%" cmd /c call "%DEMO_DIR%\start.bat" 2002 127.0.0.1 %PORT% demo-l1

echo.
echo Waiting for match result. This finishes when server\data.csv is generated.
echo To change speed, set ROUND_TIMEOUT_MS before running this script.

set /a WAITED=0

:wait_loop
if exist "%SERVER_DIR%\data.csv" goto done
timeout /t 2 /nobreak >nul
set /a WAITED=%WAITED%+2
if %WAITED% GEQ %WAIT_TIMEOUT_SEC% goto timeout
goto wait_loop

:done
echo.
echo Match finished.
echo Outputs:
echo   "%SERVER_DIR%\replay.txt"
echo   "%SERVER_DIR%\debug_replay.txt"
echo   "%SERVER_DIR%\client_debug.txt"
echo   "%SERVER_DIR%\data.csv"
echo   "%SERVER_DIR%\log.txt"
echo.
echo Score file:
type "%SERVER_DIR%\data.csv"
goto end

:timeout
echo.
echo [ERROR] Timed out before server\data.csv was generated.
echo Check "%SERVER_DIR%\log.txt" and the server/client/demo command windows.
goto fail

:fail
if /i not "%NO_PAUSE%"=="1" pause
exit /b 1

:end
if /i not "%NO_PAUSE%"=="1" pause
exit /b 0
