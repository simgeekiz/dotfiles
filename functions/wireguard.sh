
# ~/.dotfiles/functions/wireguard.sh
# WireGuard helper functions
# Simple aliases are in ~/.dotfiles/wireguard/wireguard_aliases.sh
# Author: Simge Ekiz
# License: MIT

if ! command -v wg-quick >/dev/null 2>&1; then
  return
fi


: "${WG_IFACE:=wg0}"

# === Status ===

# boot setting, service state, real interface state.
wgstatus() {
  printf 'enabled at boot : %s\n' "$(systemctl is-enabled "wg-quick@${WG_IFACE}" 2>&1)"
  printf 'service state   : %s\n' "$(systemctl is-active "wg-quick@${WG_IFACE}" 2>&1)"
  echo '--- interface ---'
  sudo wg show "$WG_IFACE" 2>/dev/null || echo "${WG_IFACE} is down"
}


# === Boot configuration ===

# Control start-at-boot:  wgboot on | off | (no argument = show)
# "off" does not stop a tunnel that is already running.
# Do NOT turn this off on the VPS (server side).
wgboot() {
  case "$1" in
    on)  sudo systemctl enable  "wg-quick@${WG_IFACE}" ;;
    off) sudo systemctl disable "wg-quick@${WG_IFACE}" ;;
    "")  systemctl is-enabled "wg-quick@${WG_IFACE}" ;;
    *)   echo "usage: wgboot [on|off]" >&2; return 1 ;;
  esac
}