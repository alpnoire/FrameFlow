# FrameFlow

**A local-first Windows file converter with a Ctrl + drag radial format menu.**

FrameFlow is a branded, locally built fork of Filee. It keeps the fast cursor-centred format donut and the offline conversion engines, with separate branding and its own settings directory.

## Run
Double-click run.bat. The app starts in the system tray and enables the global drag shortcut.

## Convert an image
1. Open File Explorer.
2. Hold **Ctrl** and drag one or more image files.
3. The format donut appears at your cursor.
4. Drop on **PDF**, **JPG**, **PNG**, **WEBP**, or another available format.
5. The converted copy is saved next to the original. The original is not overwritten.

## Build from source
- Windows 10/11, x64
- .NET 10 SDK

Run build.bat. The standalone executable is written to publish\FrameFlow.exe.

## Privacy and storage
Conversions run locally. FrameFlow does not upload files. Its settings and history are stored separately in %APPDATA%\FrameFlow; it does not share settings or its single-instance lock with the separately installed Filee app.

## Attribution
FrameFlow is based on Filee (https://github.com/KnifeLemon/Filee) by Myeonggu Kim (KnifeLemon) and contributors. The upstream MIT license and copyright notice are retained in LICENSE. See FRAMEFLOW-NOTICE.md and UPSTREAM-FILEE-README.md.

## Update channel
Automatic updates are disabled in this fork until FrameFlow has its own release repository. This prevents an upstream Filee release from replacing the branded build.
