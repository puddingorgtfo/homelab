# Homelab

One server at home that does jobs people usually rent online services for: photo backup, file sync, a
password manager, searchable documents, smart home control, remote desktops and AI models.

It runs 85 containers on a single Docker machine (December 2026). This repo holds the Docker Compose files
for most of them, the workflows built to watch over them, and notes on how the server is put together.

The public copy of this repo is cleaned first: addresses, domains, accounts and keys are replaced with
placeholders, and some private projects are left out.

## How it fits together

```mermaid
flowchart TB
    people(["Browsers and phone apps"])
    mine(["My own devices"])

    subgraph server["Dell PowerEdge T620 running Proxmox VE"]
        subgraph docker["Docker machine, 85 containers"]
            tunnel["Cloudflare Tunnel"]
            proxy["Nginx Proxy Manager"]
            auto["n8n<br/>automation, monitoring"]
            apps["Apps<br/>photos, files, documents,<br/>smart home, desktops"]
            ai["AI on the GPU<br/>Open WebUI, Ollama, Qdrant"]
            login["Authentik<br/>one login for many apps"]
        end
        vpn["Tailscale VPN<br/>into the home network"]
        cpu["AI on the CPU<br/>larger models"]
    end

    alerts(["Telegram"])
    nas[("NAS, 26 TB")]

    people --> tunnel --> proxy
    mine --> vpn --> docker
    proxy --> auto & apps & ai
    apps -.->|sign-in| login
    ai --> cpu
    auto --->|AI diagnosis| alerts
    apps --->|files, backups| nas
```

- **Web traffic** comes in through a Cloudflare Tunnel, which needs no open port on the router. Nginx Proxy Manager
  then passes each address to the right container.
- **My own devices** can also reach the home network directly over Tailscale, a private VPN.

## The custom parts

### One login for many apps

[Authentik](docker/infrastructure/authentik/) signs me in to Guacamole, Immich, Nextcloud, Portainer,
Stirling PDF and Vaultwarden through OpenID Connect, so I don't sign in to each one separately.
Vaultwarden still asks for its master password, because that is what unlocks the vault.

### Remote desktop in a browser

[Guacamole](docker/remote-access/guacamole/) opens the desktops and terminals of machines at home in a
browser tab. The computer I connect from needs nothing installed.

### AI models that run at home

Models of around 7 billion parameters run mostly on an Nvidia Quadro P2200. Larger ones, labelled 30B and 35B,
run more slowly on the processors in a separate container. [Open WebUI](docker/ai/ollama/) puts them all
behind one chat page.

There is also a small research assistant. Every 15 minutes n8n, a workflow tool, checks a folder of my
notes and adds what is new to Qdrant, a search index, so a local model can look things up in them.

### A monitoring bot that asks AI what went wrong

[Four n8n workflows](scripts/n8n-workflows/homelab-monitor/) are built to act like a small on-call team:

1. Every five minutes, one checks the main containers, the NAS, the internet connection and the server.
2. If a container is down, it restarts it. If that doesn't help, it pulls a fresh copy and tries again.
3. If the container is still down, the last lines of its log go to Claude, and a short diagnosis
   arrives on Telegram.
4. The other two watch n8n itself and, when switched on, take questions by chat.

A monitor can't report its own crash, so a [short script](scripts/n8n-watchdog.sh) outside n8n checks
every minute that n8n is still up, and restarts it if not.

### n8n automations

[n8n](docker/automation/n8n/) has 34 workflows switched on. The busiest one shown here is its own health check,
which has run more than 440,000 times since February 2026. The others do everyday jobs, such as indexing my notes
and publishing video clips, and stay private.

## What runs here

### Access and security

| Service | What it does |
|---------|--------------|
| [Cloudflare Tunnel](docker/infrastructure/cloudflared/) | Brings in outside web traffic |
| [Nginx Proxy Manager](docker/infrastructure/nginx-proxy-manager/) | Sends each address to the right container and handles HTTPS certificates |
| [Authentik](docker/infrastructure/authentik/) | Single sign-on: one login for several apps |
| [Vaultwarden](docker/productivity/vaultwarden/) | Password manager that works with the Bitwarden apps |
| [Guacamole](docker/remote-access/guacamole/) | Remote desktops and terminals in a browser tab |
| [Pi-hole](docker/infrastructure/pihole/) | DNS and ad blocking for devices at home |
| [Tailscale](docker/infrastructure/tailscale/) | Private VPN, in its own small container on Proxmox |

### Photos, files and documents

| Service | What it does |
|---------|--------------|
| [Immich](docker/photos/immich/) | Photo and video backup from phones, with search |
| [Nextcloud](docker/productivity/nextcloud/) | File sync and sharing |
| [Paperless-ngx](docker/productivity/paperless-ngx/) | Turns scanned paper into searchable documents |
| [Stirling PDF](docker/tools/stirling-pdf/) | Merges, splits, converts and reads PDFs |
| [SFTPGo](docker/tools/sftpgo/) | File transfer over SFTP or a web page |
| [Obsidian](docker/productivity/obsidian/) | Notes app, opened in a browser |
| [Linkwarden](docker/productivity/linkwarden/) | Bookmarks, with a saved copy of each page |
| [Mealie](docker/productivity/mealie/) | Recipes and meal planning |
| [WordPress](docker/productivity/wordpress/) | Website |

### Smart home

| Service | What it does |
|---------|--------------|
| [Home Assistant](docker/smart-home/homeassistant/) | Controls and automates the house |
| [Zigbee2MQTT](docker/smart-home/zigbee2mqtt/) | Connects Zigbee lights, sensors and switches |
| [Mosquitto](docker/smart-home/mosquitto/) | Carries messages between the two |

### AI and automation

| Service | What it does |
|---------|--------------|
| [Ollama and Open WebUI](docker/ai/ollama/) | Runs AI models on my own hardware, with a chat page |
| [Qdrant](docker/ai/qdrant/) | Search index that finds notes by meaning |
| [n8n](docker/automation/n8n/) | Workflow automation, 34 workflows switched on |
| [Browserless](docker/tools/browserless/) | A Chrome browser that programs can drive |
| [Content media](docker/automation/content-media/) | Small web server for images the workflows make |

### Media

| Service | What it does |
|---------|--------------|
| [Plex](docker/media/plex/) and [Jellyfin](docker/media/jellyfin/) | Stream films, shows and music to any screen |
| [Audiobookshelf](docker/media/audiobookshelf/) and [Calibre](docker/media/calibre/) | Audiobooks, podcasts and e-books |

### Monitoring and tools

| Service | What it does |
|---------|--------------|
| [Uptime Kuma](docker/monitoring/uptime-kuma/) | Runs 27 checks and keeps the uptime history |
| [Speedtest Tracker](docker/monitoring/speedtest-tracker/) | Internet speed over time |
| [Homepage](docker/infrastructure/homepage/) | Start page with links to everything |
| [Portainer](docker/infrastructure/portainer/) | Web page for managing the containers |
| [SearXNG](docker/search/searxng/) | Private search across many search engines |
| [SQL practice](docker/databases/sql-practice/) | A real SQL Server to practise on |
| [IT Tools](docker/tools/it-tools/) and [Dumbpad](docker/tools/dumbpad/) | Small developer tools and a shared notepad |

Also in the repo but not running right now: [RomM](docker/gaming/romm/), a game library.

## Hardware

| Part | Details |
|------|---------|
| Server | Dell PowerEdge T620, two Xeon E5-2640 v2 (16 cores, 32 threads), 128 GB memory |
| Graphics card | Nvidia Quadro P2200, 5 GB, handed to the Docker machine |
| Fast storage | 4 TB NVMe drive for the virtual machines, 250 GB SSD for Proxmox itself |
| NAS | QNAP, 26 TB, shared over NFS |
| Docker machine | Ubuntu 24.04 with 6 cores and 32 GB memory |
| Other machines | TrueNAS with its own RAID card, Windows, the CPU-only AI container, Tailscale |

More detail is in [proxmox/](proxmox/).

## Backups

Proxmox backs up the whole Docker machine to the NAS every Sunday and keeps the last three copies. That
includes the containers' settings and databases stored on it. The Compose files and docs are in Git too.

The [rebuild guide](HOMELAB-DISASTER-RECOVERY.md) covers a broken container, machine, server or NAS.

## Use a Compose file yourself

You need Docker with the Compose plugin.

1. Copy the service's folder.
2. If it has a `.env.example`, copy that to `.env` and fill it in. If there is none, put every `${NAME}` from
   `compose.yml` in a new `.env`.
3. Change folder paths such as `/mnt/nas/...` and `/srv/docker/...` to your own.
4. Create the network most of these services share: `docker network create npm_default`. Skip this if you
   run Nginx Proxy Manager from this repo, because [starting it](docker/infrastructure/nginx-proxy-manager/)
   creates the network.
5. Run `docker compose up -d` in the folder.

Values to replace look like `your-...`, `YOUR_...`, `change-me` or `<NAS_IP>`.

## Where things are

| Folder | Contents |
|--------|----------|
| [docker/](docker/) | One folder per service, grouped by type |
| [scripts/](scripts/) | Watchdog script and exported n8n workflows |
| [proxmox/](proxmox/) | The server, its virtual machines, storage and network |
| [configs/](configs/) | Home Assistant and Homepage settings |
| [system/](system/) | Mounts, Docker and network settings of the Docker machine |
