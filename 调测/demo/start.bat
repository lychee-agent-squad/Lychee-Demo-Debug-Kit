@echo off
chcp 65001 >nul
rem Start the official L1 demo reference client (native exe, no Java needed). Default player 2002.
rem Usage:  start.bat [playerId] [host] [port] [playerName]
setlocal

set "PLAYER_ID=%~1"
if "%PLAYER_ID%"=="" set "PLAYER_ID=2002"

set "BACKEND_HOST=%~2"
if "%BACKEND_HOST%"=="" set "BACKEND_HOST=127.0.0.1"

set "BACKEND_PORT=%~3"
if "%BACKEND_PORT%"=="" set "BACKEND_PORT=30000"

set "PLAYER_NAME=%~4"
if "%PLAYER_NAME%"=="" set "PLAYER_NAME=demo-l1"

set "BIN=%~dp0l1-demo.exe"

if not exist "%BIN%" (
  echo [ERROR] Missing L1 demo exe: "%BIN%"
  exit /b 1
)

"%BIN%" --backend-host=%BACKEND_HOST% --backend-port=%BACKEND_PORT% --player-id=%PLAYER_ID% --player-name=%PLAYER_NAME%
