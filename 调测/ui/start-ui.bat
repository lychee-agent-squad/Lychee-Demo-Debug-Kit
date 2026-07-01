@echo off
rem Start the Lychee WebGL replay UI (Windows).
rem The official Linux WebGL build is already pre-extracted under ui\. This script only:
rem   1. if server\replay.txt exists, sync it to the build's StreamingAssets\replay.txt;
rem   2. call the build's own start.bat to launch a local HTTP server (PowerShell built-in, port 9091).
rem Default URL: http://127.0.0.1:9091/litchi_delivery_replay/
setlocal enabledelayedexpansion

set "UI_DIR=%~dp0"
set "ROOT=%UI_DIR%.."

set "UI_BUILD="
for /d %%D in ("%UI_DIR%LycheeReplay_WebGL_*") do (
  if not defined UI_BUILD set "UI_BUILD=%%~fD"
)
if not defined UI_BUILD (
  echo [ERROR] UI build folder not found: %UI_DIR%LycheeReplay_WebGL_*\
  echo         It should be pre-extracted in this kit. If cloned from GitHub, install Git LFS and run: git lfs pull
  pause
  exit /b 1
)

if not exist "%UI_BUILD%\start.bat" (
  echo [ERROR] Build is missing start.bat: %UI_BUILD%\start.bat
  pause
  exit /b 1
)

if exist "%ROOT%\server\replay.txt" (
  if exist "%UI_BUILD%\StreamingAssets" (
    copy /Y "%ROOT%\server\replay.txt" "%UI_BUILD%\StreamingAssets\replay.txt" >nul 2>nul
    echo Synced latest replay to "%UI_BUILD%\StreamingAssets\replay.txt"
  )
) else (
  echo No server\replay.txt found; the bundled sample replay will play. Run a match first to generate a replay.
)

echo Starting UI local server (port 9091)...
call "%UI_BUILD%\start.bat"
endlocal
