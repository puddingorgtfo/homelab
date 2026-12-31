# Pi-hole

DNS server and ad blocker. It answers lookups for every device that uses it, and refuses the ones for known ad
servers.

## Ports

| Port | Purpose |
|------|---------|
| 53 | DNS (TCP + UDP) |
| 8081 | Web admin UI |

## Configuration

| Variable | Description |
|----------|-------------|
| `PIHOLE_WEBPASSWORD` | Admin UI password. Pi-hole 6 only reads it as `FTLCONF_webserver_api_password`, so use that name in the compose file |
| `PIHOLE_PORT` | Web UI port (default: 8081) |
| `TZ` | Timezone |

## Notes

- A wildcard record can send every service name straight to NPM, so traffic from inside the house stays inside.
  Put `address=/yourdomain.com/<DOCKER_HOST_IP>` in a file in `/etc/dnsmasq.d/`. Pi-hole 6 ignores that folder
  until you turn on the setting `misc.etc_dnsmasq_d`.
- To cover the whole home network, set Pi-hole as the DNS server in your router's DHCP settings.
- Blocklists are managed under Group Management → Adlists.
- If Pi-hole goes down, local DNS breaks. Services are still reachable by IP but
  hostname-based access will fail until Pi-hole is back up.
- **Official docs**: https://docs.pi-hole.net/
