@echo off
setlocal

:: Resolve full path to signage.html in the current script directory
set "SIGNAGE_PATH=%~dp0signage.html"
set "SIGNAGE_URL=file:///%SIGNAGE_PATH:\=/%"
set "KIOSK_PROFILE=%TEMP%\praytime-signage-kiosk"

:: Locate Microsoft Edge executable
set "MSEDGE_EXE="
if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" (
    set "MSEDGE_EXE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
) else if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" (
    set "MSEDGE_EXE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
) else if exist "%LocalAppData%\Microsoft\Edge\Application\msedge.exe" (
    set "MSEDGE_EXE=%LocalAppData%\Microsoft\Edge\Application\msedge.exe"
)

echo Starting PrayTime Signage in Microsoft Edge Kiosk Mode...
echo Target: "%SIGNAGE_URL%"

if defined MSEDGE_EXE (
    start "" "%MSEDGE_EXE%" --kiosk "%SIGNAGE_URL%" --edge-kiosk-type=fullscreen --no-first-run --autoplay-policy=no-user-gesture-required --user-data-dir="%KIOSK_PROFILE%"
) else (
    start "" msedge --kiosk "%SIGNAGE_URL%" --edge-kiosk-type=fullscreen --no-first-run --autoplay-policy=no-user-gesture-required --user-data-dir="%KIOSK_PROFILE%"
)

endlocal
