# n8n: automation and monitoring

[n8n](https://n8n.io/) connects apps and scripts into workflows. This page is about the biggest thing built with
it here: workflows to watch the rest of the homelab. The workflow files are in
[scripts/n8n-workflows/homelab-monitor](../../../scripts/n8n-workflows/homelab-monitor/).

## The monitoring system

```
every 5 min   Health monitor ──► restarts what is down ──► still down? ──► AI diagnosis ──► Telegram
every minute  Self-check     ──► restarts n8n if its health page fails
on a message  Chat agent     ◄─► you, on Telegram (optional)
every minute  Host script    ──► restarts the n8n container, runs outside n8n
```

| Part | What it does |
|------|--------------|
| Health monitor | Checks the containers in the table below, the Docker machine, the NAS, the NFS mount, the internet connection and the proxy |
| AI diagnosis | Sends the last log lines of a container that stays down to Claude, and the answer to Telegram |
| Self-check | Watches n8n's own health page |
| Chat agent | Answers questions and restarts services on request |
| [n8n-watchdog.sh](../../../scripts/n8n-watchdog.sh) | Runs from cron, so it still works when n8n doesn't |


### What happens when a container is down

1. The next check, at most five minutes later, notices it and runs `docker compose restart`.
2. If that doesn't help, the following check restarts it once more. After that it pulls a fresh image and recreates the
   container.
3. When the tries run out, the AI diagnosis runs **once** and sends you a message. The monitor then leaves the
   container alone, so you don't get the same alert every five minutes.
4. If one of the tries works, you get a short "resolved" message instead.

How many tries a container gets depends on how much it matters:

| Tier | Containers | Tries before an alert |
|------|------------|-----------------------|
| Critical | Nginx Proxy Manager, Pi-hole, Cloudflare Tunnel, n8n | 3 |
| Important | Home Assistant, Nextcloud, Immich, Portainer, Vaultwarden, Mosquitto | 4 |
| Best effort | Paperless, Plex and Jellyfin | 2 |

A NAS or internet outage only sends an alert, because a script can't fix that. A missing NFS mount gets
`sudo mount -a` first.

### Asking the chat agent

```
you:  what's broken?
bot:  1 active incident: nextcloud-app, down 14 min, waiting for a manual fix.

you:  show me its logs
bot:  ... (last 30 lines)

you:  restart it
bot:  nextcloud-app restarted successfully

you:  how much space is left on the NAS?
bot:  NAS: 19000GB free of 26000GB
```

It can also show the status of every container, clear an incident, and check, start, stop or reboot the Docker machine
through Proxmox. The Telegram trigger only accepts messages from the chat ID you set, so set yours before you switch
the workflow on.

## Setup

### 1. Start n8n

Copy `.env.example` to `.env`, fill it in, and run `docker compose up -d`.

| Variable | Description |
|----------|-------------|
| `N8N_PORT` | Web page and API port (default 5678) |
| `N8N_HOST` | Address n8n listens on |
| `N8N_PROTOCOL` | `http` or `https` |
| `N8N_SECURE_COOKIE` | `false` if you open it over plain HTTP |
| `N8N_DATA_DIR` | Folder for n8n's data. Use a local disk, because the database doesn't like NFS |
| `N8N_API_KEY` | Key for other tools that use n8n's API |
| `ANTHROPIC_API_KEY` | Optional, for your own Code nodes. The monitoring workflows use n8n's saved credentials instead |
| `WEBHOOK_URL` | Public address, for services that call n8n back |
| `TZ` | Timezone, such as `America/New_York` |

The monitoring workflows need these parts of [compose.yml](compose.yml):

```yaml
volumes:
  - /var/run/docker.sock:/var/run/docker.sock   # talk to Docker
  - /mnt/nas/n8n:/mnt/nas/n8n                   # shared state file
group_add:
  - "984"                                       # the docker group's number on the host
environment:
  - NODE_FUNCTION_ALLOW_BUILTIN=*               # http, https and fs in Code nodes
  - NODE_FUNCTION_ALLOW_EXTERNAL=node-ssh       # SSH in Code nodes
```

With the Docker socket mounted, n8n controls every container on the machine. Protect it like an admin account.

### 2. Import the workflows

See [homelab-monitor](../../../scripts/n8n-workflows/homelab-monitor/) for the files, the credentials they need and the
values to replace.

### 3. Make a folder for the state file

The workflows share one file that says what is down and since when. The health monitor writes it, but the folder has
to be there:

```bash
mkdir -p /mnt/nas/n8n
```

### 4. Install the host script

See [scripts/](../../../scripts/).
