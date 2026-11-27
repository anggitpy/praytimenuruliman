@echo off
setlocal

:: Start local offline HTTP server (required for local ES module importmap without internet)
set "SIGNAGE_PORT=8787"
set "SIGNAGE_URL=http://127.0.0.1:%SIGNAGE_PORT%/signage.html"
set "KIOSK_PROFILE=%TEMP%\praytime-signage-kiosk"

where node >nul 2>&1
if %ERRORLEVEL%==0 (
    echo Starting local offline signage server on port %SIGNAGE_PORT%...
    start "PrayTime Signage Server" /min node "%~dp0server.js"
    timeout /t 1 /nobreak >nul
) else (
    echo Warning: Node.js not found. Ensure a local web server ^(e.g. Laragon^) is serving signage.html.
)

:: Locate Microsoft Edge executable
set "MSEDGE_EXE="
if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" (
    set "MSEDGE_EXE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
) else if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" (
    set "MSEDGE_EXE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
) else if exist "%LocalAppData%\Microsoft\Edge\Application\msedge.exe" (
    set "MSEDGE_EXE=%LocalAppData%\Microsoft\Edge\Application\msedge.exe"
)

echo Starting PrayTime 3D Signage in Microsoft Edge Kiosk Mode...
echo Target: "%SIGNAGE_URL%"

if defined MSEDGE_EXE (
    start "" "%MSEDGE_EXE%" --kiosk "%SIGNAGE_URL%" --edge-kiosk-type=fullscreen --no-first-run --autoplay-policy=no-user-gesture-required --user-data-dir="%KIOSK_PROFILE%"
) else (
    start "" msedge --kiosk "%SIGNAGE_URL%" --edge-kiosk-type=fullscreen --no-first-run --autoplay-policy=no-user-gesture-required --user-data-dir="%KIOSK_PROFILE%"
)

endlocal
