#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  echo "Run this as the target desktop user, not as root." >&2
  exit 1
fi

run() {
  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf 'DRY-RUN:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

run sudo pacman -S --needed volumeicon cbatticon nwg-bar

config_file="${HOME}/.config/waybar/config.jsonc"
if [[ -f "${config_file}" ]]; then
  run perl -0pi -e 's/"modules-right": \["power-profiles-daemon", "pulseaudio", "network", "battery", "tray", "custom\/power"\]/"modules-right": ["power-profiles-daemon", "network", "battery", "tray", "custom\/power"]/g' "${config_file}"
fi

run bash "${HOME}/.config/hypr/scripts/start-status-applets.sh"

if pidof waybar >/dev/null 2>&1; then
  run kill -SIGUSR2 "$(pidof waybar)"
fi
