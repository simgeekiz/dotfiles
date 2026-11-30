# WireGuard commands

These commands assume Linux, `wg-quick`, systemd, and an interface called `wg0`
The shell helpers in `wireguard_functions.sh` wrap most of these (shown in brackets).

## 1. Connect / disconnect [`wgup`, `wgdown`]

```bash
sudo wg-quick up wg0      # reads /etc/wireguard/wg0.conf
sudo wg-quick down wg0    # removes the interface, peers disconnect
```

## 2. Check state [`wgstatus`, `wgip`, `wgshow`]

WireGuard (`wg-quick`) can run in two ways, and systemd only knows about one of them:

| Method          | Start                               | Stop                               | Does systemd know about it? |
| --------------- | ----------------------------------- | ---------------------------------- | --------------------------- |
| Direct          | `sudo wg-quick up wg0`              | `sudo wg-quick down wg0`           | No                          |
| Systemd service | `sudo systemctl start wg-quick@wg0` | `sudo systemctl stop wg-quick@wg0` | Yes                         |

Both create the same `wg0` tunnel. Pick one method per machine and stay with it.
Mixing them causes errors (see 2.5).

### 2.1 Check whether WireGuard starts automatically at boot

```bash
sudo systemctl is-enabled wg-quick@wg0 # starts at boot?
```

**Possible results:**
|
| `is-enabled` | Meaning |
| ------------ | ----------------------------------------------------- |
| `enabled` | starts automatically at boot |
| `disabled` | does not start at boot |
| `static` | unit cannot be enabled or disabled the usual way |
| `masked` | blocked from starting |
| `not-found` | systemd does not know the unit (tools not installed?) |

### 2.2 Check whether WireGuard is currently running

```bash
sudo systemctl is-active wg-quick@wg0 # service running now?
```

**Possible results:**

| Result     | Meaning                                           |
| ---------- | ------------------------------------------------- |
| `active`   | The service is running.                           |
| `inactive` | The service is stopped.                           |
| `failed`   | The service failed.                               |
| `unknown`  | systemd does not recognize the unit or its state. |

**Note:** `is-active` only reports on the systemd service, not on the tunnel itself.
If you started the tunnel directly with `wg-quick up wg0`, it shows `inactive` even though the tunnel is up and `sudo wg show` lists it.

### 2.3 Check the actual WireGuard interface [`wgshow`, `wgip`]

```bash
sudo wg show                  # all interfaces: peers, latest handshake, transfer
sudo wg show wg0              # only wg0
ip address show dev wg0       # does the interface exist, and with which address
```

This displays interfaces, public keys, listening ports, peers, endpoints, allowed IPs, latest handshakes, and transfer counters.

This is the real state of the tunnel, whichever method started it. If the interface does not exist, the tunnel is down or has a different name.

No `latest handshake` line for a peer means no successful contact yet.

### 2.4 All three checks at once [`wgstatus`]

`wgstatus` prints the boot setting, the service state, and then `wg show`.

```bash
systemctl is-enabled wg-quick@wg0
systemctl is-active wg-quick@wg0
sudo wg show
```

Run the systemctl checks without `sudo` if your system permits it; use `sudo` for WireGuard details.

### 2.5 Combinations at a glance

| Enabled    | Active     | What it means                                                     |
| ---------- | ---------- | ----------------------------------------------------------------- |
| `enabled`  | `active`   | Connects at boot and is connected now. Typical for a VPS.         |
| `enabled`  | `inactive` | Will connect at next boot, but is off now.                        |
| `disabled` | `active`   | Connected now (via `start`), but will not come back after reboot. |
| `disabled` | `inactive` | Off, and manual control only. Typical for a laptop.               |

There are two separate concepts:

- **Enabled at boot:** Determines whether WireGuard is configured to start automatically when Linux boots.
- **Currently active:** Determines whether the WireGuard service is running right now.

For example, WireGuard can be:

- Enabled and active.
- Enabled but inactive.
- Disabled but active.
- Disabled and inactive.

Disabling automatic startup does not necessarily disconnect an existing VPN connection.

## 3. Control the service (systemd)

These commands change what the systemd service `wg-quick@wg0` does. There are two separate
things to control:

- **At boot:** does the tunnel connect by itself when the computer starts? (`enable`, `disable`)
- **Right now:** should the tunnel be running at this moment? (`start`, `stop`)

Use the systemd commands only if you manage the tunnel through systemd (typically the VPS).
Otherwise use `wg-quick up` and `wg-quick down` from section 1.

- **Do not mix the two methods.** If the tunnel was started with `wg-quick up wg0` and you
  then run `systemctl start wg-quick@wg0`, the service fails because `wg0` already exists.
  Run `sudo wg-quick down wg0` first, then start it the way you want.

- A tunnel started directly with `wg-quick up` can be up while the service shows `inactive`.

### 3.1 enable/disable automatic startup at boot, systemd [`wgboot on|off`]

```bash
# Connect automatically at every boot
sudo systemctl enable wg-quick@wg0

# Stop connecting automatically; you control it manually
sudo systemctl disable wg-quick@wg0

```

- `enable` and `disable` only affect the **next boot**. They do not start or stop the tunnel now.
  To stop it now: `sudo wg-quick down wg0` or `sudo systemctl stop wg-quick@wg0`.  
  To start it now: `sudo wg-quick up wg0` or `sudo systemctl start wg-quick@wg0`.
- Laptop: usually `disable`, then connect by hand when you need it.
- VPS (server): keep `enable`, so clients can reconnect after a reboot.

- To do both in one step;

  ```bash
  # connect at every boot and start it now
  sudo systemctl enable --now wg-quick@wg0
  # stop connecting at boot and stop it now
  sudo systemctl disable --now wg-quick@wg0
  ```

### 3.2 Right now: start and stop through systemd

```bash
# To connect it immediately, start the tunnel now
sudo systemctl start wg-quick@wg0
# To disconnect it immediately, stop the tunnel now
sudo systemctl stop wg-quick@wg0
# stop and start (briefly disconnects all peers)
sudo systemctl restart wg-quick@wg0
```

- `start`, `stop` and `restart` only affect **now**. They do not change the boot setting.
- Do not restart casually on a remote VPS if your SSH session depends on the tunnel.

### 3.3 Service status

```bash
# Detailed service status plus the most recent log lines
sudo systemctl status wg-quick@wg0 --no-pager -l
```

- `--no-pager` prints everything at once instead of opening a scrollable view.
- `-l` stops long lines from being cut off.
- For more log history, see `journalctl -u wg-quick@wg0` in the Logs section.

## 4. Apply config changes [`wgsync`]

After editing `/etc/wireguard/wg0.conf`, the running interface does not notice.

Adding or changing peers without dropping anyone:

```bash
sudo wg syncconf wg0 <(sudo wg-quick strip wg0)
```

Limits: the interface must already be up, and it does not apply `Address`, routes, DNS or
`PostUp`/`PostDown`. For those, do a down/up (briefly disconnects all clients):

```bash
sudo wg-quick down wg0 && sudo wg-quick up wg0
# or, if managed by systemd
sudo systemctl restart wg-quick@wg0
```

**Note:** Do not restart casually on a remote VPS if your SSH session depends on the tunnel.

## 5 Logs [`wglogs`]

```bash
sudo journalctl -u wg-quick@wg0 -n 50 --no-pager
sudo journalctl -u wg-quick@wg0 -f     # Follow new log entries
```

- Last 50 log lines of the service
  '''
  wglogs() {
  sudo journalctl -u "wg-quick@${WG_IFACE}" -n 50 --no-pager
  }
  '''

## 6. Check whether the interface exists

```bash
ip link show wg0
ip address show dev wg0
```

If the interface does not exist, it may currently be down or may have a different name.
