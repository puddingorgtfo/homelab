# Nginx Proxy Manager

Reverse proxy with a web GUI. Routes external/internal traffic to backend services and
handles SSL certificate issuance and renewal via Let's Encrypt automatically.

## Ports

| Port | Purpose |
|------|---------|
| 80 | HTTP (redirect to HTTPS) |
| 81 | Admin web UI |
| 443 | HTTPS |

## Configuration

| Variable | Description |
|----------|-------------|
| `NPM_DB_PASSWORD` | MariaDB password for NPM's internal database |
| `NPM_ROOT_PASSWORD` | MariaDB root password |

## Notes

- Start it with `docker compose -p npm up -d`. The project name `npm` makes Docker call its network `npm_default`,
  which is the network most other services in this repo join. NPM reaches them there by container name.
- After the first start, open port 81 to create the admin account.
- SSL certs are auto-renewed by NPM. Each proxy host can have HTTP/2, WebSockets,
  custom headers, and access lists configured via the UI.
- **Official docs**: https://nginxproxymanager.com/guide/
