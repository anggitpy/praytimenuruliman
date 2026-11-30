#!/usr/bin/env bash
# Offline kiosk launcher for PrayTime 3D signage on Ubuntu.
# Starts/validates the local HTTP server, then keeps the browser in kiosk mode.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PORT="${SIGNAGE_PORT:-8787}"
HOST="127.0.0.1"
URL="http://${HOST}:${PORT}/signage.html"
PROFILE="${SIGNAGE_PROFILE:-${HOME}/.cache/praytime-signage-kiosk}"
LOG="${SIGNAGE_LOG:-/tmp/praytime-signage.log}"

# Optional: SIGNAGE_FPS=1 adds the on-screen FPS meter.
if [ -n "${SIGNAGE_FPS:-}" ]; then
  URL="${URL}?fps=${SIGNAGE_FPS}"
fi

# nvm Node is not on PATH when launched from an autostart .desktop entry.
export NVM_DIR="${NVM_DIR:-${HOME}/.nvm}"
if [ -s "${NVM_DIR}/nvm.sh" ]; then
  # shellcheck disable=SC1091
  . "${NVM_DIR}/nvm.sh"
fi

mkdir -p "$PROFILE"

start_server() {
  if curl -fsS -o /dev/null "$URL"; then
    return 0
  fi

  echo "$(date '+%F %T') Starting local signage server..." >>"$LOG"
  if command -v node >/dev/null 2>&1; then
    PORT="$PORT" nohup node "${REPO_DIR}/server.js" >>"$LOG" 2>&1 &
  elif command -v python3 >/dev/null 2>&1; then
    nohup python3 -m http.server "${PORT}" --bind "${HOST}" --directory "${REPO_DIR}" >>"$LOG" 2>&1 &
  else
    echo "Need node or python3 to serve signage.html" >&2
    return 1
  fi

  for _ in $(seq 1 40); do
    curl -fsS -o /dev/null "$URL" && return 0
    sleep 0.25
  done

  echo "Signage server did not come up; see $LOG" >&2
  return 1
}

start_server

# SIGNAGE_BROWSER can override the choice, e.g. SIGNAGE_BROWSER=firefox.
if [ -n "${SIGNAGE_BROWSER:-}" ]; then
  BROWSER="$SIGNAGE_BROWSER"
elif command -v google-chrome >/dev/null 2>&1; then
  BROWSER="google-chrome"
elif command -v chromium >/dev/null 2>&1; then
  BROWSER="chromium"
elif command -v firefox >/dev/null 2>&1; then
  BROWSER="firefox"
else
  echo "No supported browser found (chrome/chromium/firefox)." >&2
  exit 1
fi

launch_browser() {
  if [ "$(basename "$BROWSER")" = "firefox" ]; then
    "$BROWSER" --kiosk "$URL" --no-remote --profile "$PROFILE"
    return
  fi

  FLAGS=(
    --kiosk
    --no-first-run
    --no-default-browser-check
    --disable-session-crashed-bubble
    --disable-infobars
    --autoplay-policy=no-user-gesture-required
    --user-data-dir="$PROFILE"
    --password-store=basic
  )
  if [ "${XDG_SESSION_TYPE:-}" = "wayland" ]; then
    FLAGS+=(--ozone-platform=wayland)
  fi
  "$BROWSER" "${FLAGS[@]}" "$URL"
}

echo "$(date '+%F %T') Launching kiosk: $BROWSER $URL" >>"$LOG"
while true; do
  launch_browser || true
  echo "$(date '+%F %T') Browser exited; restarting in 3s..." >>"$LOG"
  sleep 3
done
