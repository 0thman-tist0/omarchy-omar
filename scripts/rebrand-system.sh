#!/bin/bash
set -euo pipefail

# System-level rebranding (requires root).
# Updates /etc/os-release, Limine boot entry title, and the boot/login splash Logo.qml.

if (( EUID != 0 )); then
  exec sudo "$0" "$@"
fi

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR=$(dirname "$SCRIPT_DIR")
TARGET_USER=${SUDO_USER:-${USER:-root}}
TARGET_HOME=$(getent passwd "$TARGET_USER" | cut -d: -f6)
CUSTOM_SPLASH_DIR="$TARGET_HOME/.config/omarchy/custom-splash"

install -d -m 755 -o "$TARGET_USER" -g "$TARGET_USER" "$CUSTOM_SPLASH_DIR"
install -m 644 -o "$TARGET_USER" -g "$TARGET_USER" "$REPO_DIR/splash/Logo.qml" "$CUSTOM_SPLASH_DIR/Logo.qml"

sed "s|@CUSTOM_SPLASH_DIR@|$CUSTOM_SPLASH_DIR|g" \
  "$REPO_DIR/splash/omar-splash-logo.hook.in" \
  > /etc/pacman.d/hooks/90-omar-splash-logo.hook
chmod 644 /etc/pacman.d/hooks/90-omar-splash-logo.hook

install -m 644 "$CUSTOM_SPLASH_DIR/Logo.qml" /usr/share/omarchy/default/splash/ui/Logo.qml

if [[ -f /etc/os-release ]]; then
  cp /etc/os-release "/etc/os-release.bak.$(date +%s)"
  python3 - <<'PY'
path = "/etc/os-release"
with open(path) as f:
    lines = f.readlines()
out = []
for line in lines:
    if line.startswith("NAME="):
        out.append('NAME="Omar"\n')
    elif line.startswith("PRETTY_NAME="):
        out.append('PRETTY_NAME="Omar"\n')
    else:
        out.append(line)
with open(path, "w") as f:
    f.writelines(out)
PY
fi

if [[ -f /etc/default/limine ]]; then
  cp /etc/default/limine "/etc/default/limine.bak.$(date +%s)"
fi
python3 - <<'PY'
path = "/etc/default/limine"
try:
    with open(path) as f:
        lines = f.readlines()
except FileNotFoundError:
    lines = []
lines = [l for l in lines if not l.lstrip().startswith("TARGET_OS_NAME=")]
if lines and not lines[-1].endswith("\n"):
    lines[-1] += "\n"
lines.append('TARGET_OS_NAME="Omar"\n')
with open(path, "w") as f:
    f.writelines(lines)
PY

if [[ -f /boot/limine.conf ]]; then
  python3 - <<'PY'
import re
path = "/boot/limine.conf"
with open(path) as f:
    text = f.read()
updated = re.sub(r'^(/+\+?)Omarchy(\s*)$', r'\1Omar\2', text, flags=re.MULTILINE)
if updated != text:
    with open(path, "w") as f:
        f.write(updated)
PY
fi

/usr/bin/omarchy-update-boot-splash
