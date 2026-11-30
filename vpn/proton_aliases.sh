# ~/.dotfiles/vpn/proton/proton_aliases.sh
# Proton VPN CLI aliases (simple pass-through commands)
# Needs the Proton VPN CLI (`protonvpn`), not just the GUI app (`protonvpn-app`).
# The CLI and the GUI app cannot run at the same time. Close the app first.
# Managed by: ~/.dotfiles/vpn/vpn.sh

if ! command -v protonvpn >/dev/null 2>&1; then
  return
fi

# === Connect / Disconnect ===
alias proton='protonvpn connect'
alias protonoff='protonvpn disconnect'

# === Connect to a country: protoncountry US | protoncountry "United Kingdom" ===
protoncountry() {
  if [ -z "$1" ]; then
    echo "usage: protoncountry <code-or-name>" >&2
    return 1
  fi
  protonvpn connect --country "$1"
}
