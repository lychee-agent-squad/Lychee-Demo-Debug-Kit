@echo off
setlocal

set "PLAYER_ID=%~1"
if "%PLAYER_ID%"=="" set "PLAYER_ID=1001"

set "BACKEND_HOST=%~2"
if "%BACKEND_HOST%"=="" set "BACKEND_HOST=127.0.0.1"

set "BACKEND_PORT=%~3"
if "%BACKEND_PORT%"=="" set "BACKEND_PORT=30000"

set "PLAYER_NAME=%~4"
if "%PLAYER_NAME%"=="" set "PLAYER_NAME=client-l1"

set "JAR=%~dp0l1-starter-blocker-1.0.0-SNAPSHOT.jar"

if not exist "%JAR%" (
  echo [ERROR] Missing L1 demo jar: "%JAR%"
  exit /b 1
)

java -jar "%JAR%" --backend-host=%BACKEND_HOST% --backend-port=%BACKEND_PORT% --player-id=%PLAYER_ID% --player-name=%PLAYER_NAME%
