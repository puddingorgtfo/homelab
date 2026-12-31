# Infrastructure

Networking, access and management. Start Nginx Proxy Manager (NPM) first: it creates the network that most other
services join.

## Services

| Service | Description | Port |
|---------|-------------|------|
| [Nginx Proxy Manager](nginx-proxy-manager/) | Reverse proxy with automatic SSL via Let's Encrypt | 80, 81 (admin), 443 |
| [Authentik](authentik/) | Single sign-on: one login for several apps | 9001, 9444 |
| [Pi-hole](pihole/) | DNS server and ad blocker | 53 (DNS), 8081 (web UI) |
| [Portainer](portainer/) | Docker container management web UI | 9443 |
| [Cloudflare Tunnel](cloudflared/) | Brings in outside web traffic without opening router ports | |
| [Tailscale](tailscale/) | VPN for remote access from my own devices | |
| [Homepage](homepage/) | Customisable service dashboard | 3000 |
| [Uptime Kuma](../monitoring/uptime-kuma/) | Service uptime monitoring with alerting | 3001 |
| [Speedtest Tracker](../monitoring/speedtest-tracker/) | Scheduled internet speed tests with history graphs | 80 |

## Dependencies

```
Internet → Cloudflare Tunnel → NPM → internal services
Remote   → Tailscale VPN     → home network → internal services
```

Pi-hole answers DNS lookups for the devices that use it. If it goes down, those devices can't open anything by name
until they use another DNS server.
