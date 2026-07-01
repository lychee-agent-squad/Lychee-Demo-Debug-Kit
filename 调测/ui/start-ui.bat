@echo off
rem 启动荔枝争运战 WebGL 回放 UI（Windows）。
rem 本调测包已把官方 Linux 新包预解压到 ui\ 下，本脚本只负责：
rem   1. 若存在 server\replay.txt，则同步到构建包的 StreamingAssets\replay.txt；
rem   2. 调用构建包自带的 start.bat 启动本地 HTTP 服务（PowerShell/python，端口 9091）。
rem 默认地址：http://127.0.0.1:9091/litchi_delivery_replay/
setlocal enabledelayedexpansion

set "UI_DIR=%~dp0"
set "ROOT=%UI_DIR%.."

set "UI_BUILD="
for /d %%D in ("%UI_DIR%LycheeReplay_WebGL_*") do (
  if not defined UI_BUILD set "UI_BUILD=%%~fD"
)
if not defined UI_BUILD (
  echo [ERROR] 没找到 UI 构建目录：%UI_DIR%LycheeReplay_WebGL_*\
  echo         本调测包应已预解压。如从 GitHub 克隆，请安装 Git LFS 后执行：git lfs pull
  pause
  exit /b 1
)

if not exist "%UI_BUILD%\start.bat" (
  echo [ERROR] 构建包缺少 start.bat：%UI_BUILD%\start.bat
  pause
  exit /b 1
)

if exist "%ROOT%\server\replay.txt" (
  if exist "%UI_BUILD%\StreamingAssets" (
    copy /Y "%ROOT%\server\replay.txt" "%UI_BUILD%\StreamingAssets\replay.txt" >nul 2>nul
    echo 已同步最新回放到 "%UI_BUILD%\StreamingAssets\replay.txt"
  )
) else (
  echo 未发现 server\replay.txt，将播放构建包自带的示例回放。先跑一局对战即可生成回放。
)

echo 启动 UI 本地服务（端口 9091）……
call "%UI_BUILD%\start.bat"
endlocal
