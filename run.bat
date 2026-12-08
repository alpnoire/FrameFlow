@echo off
setlocal
set "FRAMEFLOW_DATA_DIR=%APPDATA%\FrameFlow"
cd /d "%~dp0"
if not exist "publish\FrameFlow.exe" (
  echo FrameFlow has not been built yet.
  echo Run build.bat once, then launch run.bat again.
  pause
  exit /b 1
)
start "" "%~dp0publish\FrameFlow.exe"
