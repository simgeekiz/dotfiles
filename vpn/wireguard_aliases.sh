# ~/.dotfiles/vpn/wireguard/wireguard_aliases.sh
# WireGuard aliases (simple pass-through commands)
# Complex operations: wgup, wgdown, wgsync, wgstatus, wgboot, wglogs
# Complex operations are in ~/.dotfiles/vpn/wireguard/functions /wireguard.sh
# (defined in ~/.dotfiles/vpn/wireguard/wireguard_functions.sh)
# Managed by: ~/.dotfiles/vpn/vpn.sh
# Managed by: ~/.dotfiles/wireguard/wireguard_aliases.sh

# Author: Simge Ekiz
# License: MIT


if ! command -v wg-quick >/dev/null 2>&1; then
  return
fi

# Interface name. Override in ~/.config/shell/local.sh if yours is not wg0.
export WG_IFACE="${WG_IFACE:-wg0}"

# === Connect by hand / Interface ===
alias wgup='sudo wg-quick up "${WG_IFACE}"'
alias wgdown='sudo wg-quick down "${WG_IFACE}"'

# === Apply config changes without dropping peers
alias wgsync='sudo wg syncconf "$WG_IFACE" <(sudo wg-quick strip "$WG_IFACE")'

# === Status and Info ===
alias wgshow='sudo wg show'
alias wgip='ip address show dev "${WG_IFACE}"'

# === Logs ===
alias wglog='sudo journalctl -u wg-quick@${WG_IFACE} -n 50 --no-pager'
alias wglogf='sudo journalctl -u wg-quick@${WG_IFACE} -f'
alias wgfollow='sudo journalctl -u "wg-quick@${WG_IFACE}" -f'

# Complex operations: wgstatus, wgbootstatus,
#                     wgboot on, wgboot off
# (defined in ~/.dotfiles/functions/wireguard.sh)


