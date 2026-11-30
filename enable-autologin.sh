#!/usr/bin/env bash
# Enable GDM auto-login for the calling user so the kiosk starts after reboot.
set -euo pipefail

if [ "$EUID" -ne 0 ]; then
  echo "This script must be run with sudo." >&2
  exit 1
fi

USER_NAME="${SUDO_USER:-${USER}}"
CONF="/etc/gdm3/custom.conf"

if [ ! -f "$CONF" ]; then
  echo "$CONF not found; this script expects GDM." >&2
  exit 1
fi

cp "$CONF" "${CONF}.bak.$(date +%Y%m%d%H%M%S)"

python3 - "$USER_NAME" "$CONF" <<'PY'
import re
import sys

user, path = sys.argv[1], sys.argv[2]
text = open(path, encoding="utf-8").read()

if "[daemon]" not in text:
    text = "[daemon]\n" + text

text, n1 = re.subn(
    r"(?m)^\s*#?\s*AutomaticLoginEnable\s*=.*$",
    "AutomaticLoginEnable = true",
    text,
)
text, n2 = re.subn(
    r"(?m)^\s*#?\s*AutomaticLogin\s*=.*$",
    f"AutomaticLogin = {user}",
    text,
)

if n1 == 0 or n2 == 0:
    lines = text.splitlines()
    idx = lines.index("[daemon]") + 1
    if n1 == 0:
        lines.insert(idx, "AutomaticLoginEnable = true")
        idx += 1
    if n2 == 0:
        lines.insert(idx, f"AutomaticLogin = {user}")
    text = "\n".join(lines) + "\n"

open(path, "w", encoding="utf-8").write(text)
PY

echo "GDM auto-login enabled for ${USER_NAME}. Reboot to apply."
