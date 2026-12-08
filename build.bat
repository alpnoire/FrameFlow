@echo off
setlocal
cd /d "%~dp0"
dotnet publish "src\Filee.App\Filee.App.csproj" -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:FileeRelease=false -o "publish"
if errorlevel 1 (
  echo.
  echo Build failed. See errors above.
  pause
  exit /b 1
)
echo.
echo FrameFlow build completed: %~dp0publish\FrameFlow.exe
pause
