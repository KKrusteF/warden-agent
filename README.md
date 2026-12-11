# <img src="icon.png" width="32" height="32" alt=""> warden-agent

Releases of `warden-agent`, the machine agent of Warden, an app for running Minecraft servers. It reports the
machine (CPU, memory, disks, network, processes), posts alerts to Discord around the clock and runs the game servers
as systemd services. This repository holds the releases and the installer.

## Install

On Linux with systemd (x86_64 or arm64):

```sh
curl -fsSL https://raw.githubusercontent.com/KKrusteF/warden-agent/main/install.sh | sudo sh
```

It downloads the latest release, checks its SHA-256 and runs `warden-agent install`, which:

- listens on the machine's Tailscale address, port 9123 (`127.0.0.1` without Tailscale);
- makes a random token in `/etc/warden-agent/token` and keeps its settings in `/etc/warden-agent/agent.env`;
- installs itself as `/usr/local/bin/warden-agent` and the `warden-agent` service.

On a machine with an earlier agent it upgrades it, keeping its address, token and settings. Arguments go to
`install`:

```sh
curl -fsSL https://raw.githubusercontent.com/KKrusteF/warden-agent/main/install.sh | sudo sh -s -- --bind 100.64.0.1:9123
```

Then add the machine in Warden with the address it printed and the token from `sudo warden-agent token`.

Keep the agent on a private network such as Tailscale: never bind it to a public address.

## Update

```sh
sudo warden-agent update
```

The game servers keep running while the agent restarts.

## Commands

```
warden-agent install         install or upgrade it on this machine (as root)
    --bind <ip:port>         where Warden reaches it (default: the Tailscale address, port 9123)
    --relay <name=url,...>   game server /status URLs to relay
    --web <ip:port>          the web page, for nginx to publish (default 127.0.0.1:9124)
warden-agent update [vX.Y.Z] download a release and restart (servers keep running)
warden-agent uninstall       remove the agent (only when it runs no servers)
warden-agent token           print the token Warden needs (as root)
warden-agent move <panel server name or uuid> [--id <id>] [--start]
                             move a server off Pterodactyl onto the agent
warden-agent move-back <id>  give a moved server back to Pterodactyl
warden-agent version
```

Each release has `warden-agent-linux-x86_64` and `warden-agent-linux-aarch64` (static binaries) with a `.sha256` each.
