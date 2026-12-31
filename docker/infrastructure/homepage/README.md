# Homepage

Customisable dashboard that aggregates all your self-hosted services into one page with
live status indicators, service widgets, and quick links.

## Ports

| Port | Purpose |
|------|---------|
| 3000 | Web UI |

## Configuration

| Variable | Description |
|----------|-------------|
| `HOMEPAGE_ALLOWED_HOSTS` | Comma-separated list of allowed hostnames (e.g. `homepage.yourdomain.com`) |

## Notes

- Configuration lives in four YAML files. There are examples in [configs/homepage/](../../../configs/homepage/).
  Put yours in the folder that `compose.yml` mounts as `/app/config`.
- Homepage connects to the Docker socket (read-only) to auto-detect running containers and
  show their status.
- Widgets that show live numbers from a service need that service's API key in `services.yaml`. Keep real keys out
  of Git.
- **Official docs**: https://gethomepage.dev/
