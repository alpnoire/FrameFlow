@echo off
setlocal
cd /d "%~dp0"
dotnet publish "src\FrameFlow.App\FrameFlow.App.csproj" -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:FrameFlowRelease=false -o "publish"
if errorlevel 1 (
  echo.
  echo Build failed. See errors above.
  pause
  exit /b 1
)
echo.
echo FrameFlow build completed: %~dp0publish\FrameFlow.exe
pause
