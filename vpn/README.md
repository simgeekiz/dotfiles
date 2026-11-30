# VPN

Notes and shell helpers for WireGuard (self-hosted on a VPS) and Proton VPN (CLI).
Generic cheatsheets only. No real keys, hosts, ports or configs live in this repo.

## Layout

```text
vpn/
├── README.md              this file
├── vpn.sh                 loader, sourced from .bashrc / .zshrc
├── local.sh.example       template for the private, untracked layer
├── wireguard/
│   ├── commands.md        connect, disconnect, status, boot behaviour, logs
│   ├── configuration.md   server + client config with placeholders
│   ├── troubleshooting.md handshake, firewall, systemd problems
│   ├── wireguard_aliases.sh    simple pass-through aliases
│   └── wireguard_functions.sh  wgup, wgdown, wgsync, wgstatus, wgboot, wglogs
└── proton/
    ├── commands.md        Proton VPN CLI cheatsheet
    └── proton_aliases.sh  proton, protonoff, protoncountry
```

## Load it

Add one line to `~/.bashrc` / `~/.zshrc`:

```bash
[ -f "$HOME/.dotfiles/vpn/vpn.sh" ] && source "$HOME/.dotfiles/vpn/vpn.sh"
```

## Private layer (not in the repo)

Real values go in `~/.config/shell/local.sh`, which `vpn.sh` sources if it exists.
Copy `local.sh.example` there and edit it. The real file is never committed.

## Keeping Proton private (optional)

The loader only sources `proton/` if the folder exists. To keep it out of the public repo:

```gitignore
# repo root .gitignore
vpn/proton/
```

If it was already committed: `git rm -r --cached vpn/proton/`, commit, and remember old
commits still contain it.

## Never commit

- `*.conf`, `*.key`, anything under `~/wgkey/`
- real endpoint IPs or hostnames, real ports, real peer public keys
- `local.sh`

Recommended repo-root `.gitignore` lines:

```gitignore
*.conf
*.key
wgkey/
local.sh
local_aliases
```



# WireGuard – Linux Administration Guide

A practical reference for managing WireGuard VPN connections on Linux, with a VPS as the server and a laptop as a client.

## Contents

- [Status checks](status.md)
- [Common commands](commands.md)
- [Configuration examples](configuration.md)
- [Troubleshooting](troubleshooting.md)

## How the pieces fit together

- `wg` displays and changes the running WireGuard interface.
- `wg-quick` is a helper for bringing an interface up and down from a configuration file.
- `systemd` can start `wg-quick@wg0` automatically at boot on Linux systems that use systemd.
- The configuration file for the interface named `wg0` is normally `/etc/wireguard/wg0.conf` on Linux.

WireGuard does not require systemd. You can use `wg-quick` directly, or manage a connection through NetworkManager or a desktop WireGuard application. Avoid managing the same interface with more than one method at the same time.

## Important security notes

- Never share or commit a private key.
- Protect configuration files containing private keys. On Linux, use `sudo chmod 600 /etc/wireguard/wg0.conf`.
- Replace every placeholder in the examples before using them.
- Keep a copy of a known-working configuration before editing it.
- If connected remotely to the VPS through this VPN, taking the interface down may disconnect your session.

**Command and Purpose**
wgu -> Connect
wgd -> Disconnect
wgst -> Show all peers
wgshow -> Show wg0
wgstatus -> Full status
wgsync -> Apply configuration changes
wgrestart -> Restart with confirmation
wgbootstatus -> Check boot setting
wgbooton -> Enable automatic startup
wgbootoff -> Disable automatic startup

One important detail: wgsync is for peer/interface WireGuard settings. Changes to addresses, routes, DNS or PostUp/PostDown may require a proper interface restart.

This keeps your dotfiles clean and consistent with your existing Git setup.
