#!/bin/bash
set -euo pipefail

REPO_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--user] [--system] [--hashcat-intel] [--all]

Options:
  --user           Install user-level OMAR customizations (default if no flag given):
                   - Session lock screen plugin (<user>.lock with OMAR wordmark)
                   - Screensaver ASCII art (~/.config/omarchy/branding/screensaver.txt)
                   - Menu labels (~/.config/omarchy/extensions/omarchy-menu.jsonc)
                   - Fastfetch About OS name (~/.config/fastfetch/config.jsonc)
  --system         Apply system-level branding (requires sudo):
                   - Boot/login splash wordmark + pacman hook
                   - /etc/os-release NAME & PRETTY_NAME -> "Omar"
                   - Limine TARGET_OS_NAME="Omar" + UKI rebuild
  --hashcat-intel  Install Intel HD Graphics 620 (Gen9) OpenCL runtime for Hashcat
  --all            Run --user, --system, and --hashcat-intel
USAGE
}

do_user=0
do_system=0
do_hashcat=0

if (( $# == 0 )); then
  do_user=1
fi

while (( $# > 0 )); do
  case "$1" in
    --user) do_user=1 ;;
    --system) do_system=1 ;;
    --hashcat-intel) do_hashcat=1 ;;
    --all) do_user=1; do_system=1; do_hashcat=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
  shift
done

if (( do_user )); then
  lock_plugin_id="${USER:-$(id -un)}.lock"
  lock_plugin_dir="$HOME/.config/omarchy/plugins/$lock_plugin_id"

  if [[ ! -d $lock_plugin_dir ]]; then
    omarchy plugin clone omarchy.lock
  fi

  install -m 644 "$REPO_DIR/lock/Logo.qml" "$lock_plugin_dir/Logo.qml"
  install -m 644 "$REPO_DIR/lock/LockView.qml" "$lock_plugin_dir/LockView.qml"

  mkdir -p "$HOME/.config/omarchy/branding"
  if [[ -f "$HOME/.config/omarchy/branding/screensaver.txt" ]]; then
    cp "$HOME/.config/omarchy/branding/screensaver.txt" "$HOME/.config/omarchy/branding/screensaver.txt.bak.$(date +%s)"
  fi
  install -m 644 "$REPO_DIR/branding/screensaver.txt" "$HOME/.config/omarchy/branding/screensaver.txt"

  mkdir -p "$HOME/.config/omarchy/extensions"
  if [[ -f "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc" ]]; then
    cp "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc" "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc.bak.$(date +%s)"
  fi
  install -m 644 "$REPO_DIR/extensions/omarchy-menu.jsonc" "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"

  mkdir -p "$HOME/.config/fastfetch"
  if [[ -f "$HOME/.config/fastfetch/config.jsonc" ]]; then
    cp "$HOME/.config/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc.bak.$(date +%s)"
  fi
  install -m 644 "$REPO_DIR/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"

  echo "Restarting omarchy-shell to load updated lock screen..."
  omarchy restart shell || true
fi

if (( do_system )); then
  sudo "$REPO_DIR/scripts/rebrand-system.sh"
fi

if (( do_hashcat )); then
  "$REPO_DIR/scripts/setup-intel-hd620-hashcat.sh"
fi
