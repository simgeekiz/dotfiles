# Proton VPN CLI

Needs the CLI package (`protonvpn`). The GUI app is `protonvpn-app`. They cannot run together.

## Is it installed?

```bash
command -v protonvpn        # CLI
command -v protonvpn-app    # GUI
```

## Connect / disconnect

```bash
protonvpn connect                          # fastest server for your plan
protonvpn connect --country US             # two-letter code or full name, case-insensitive
protonvpn connect --country "United Kingdom"
protonvpn disconnect
```

Run `protonvpn --help` for what your installed version supports.

## Is a tunnel active?

```bash
ip addr        # look for a tunnel interface (tun0, proton0, ...). Not proof it is Proton.
```

The app's connection screen is the clearest check if you use the GUI.

## GUI auto-connects when it opens

That is the app's own setting: Menu, Settings, General, Auto connect. It is separate
from the CLI aliases, which only connect when you run them.

## Aliases (in `proton_aliases.sh`)

| Alias | Runs |
| --- | --- |
| `proton` | `protonvpn connect` |
| `protonoff` | `protonvpn disconnect` |
| `protoncountry US` | `protonvpn connect --country US` |
