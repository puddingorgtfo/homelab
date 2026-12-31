# Homelab Monitor — n8n Workflows

Four n8n workflows that watch a homelab, restart what is down, and ask AI for a diagnosis when that doesn't help.
[docker/automation/n8n](../../../docker/automation/n8n/) explains how they work together.

## Workflows

| File | Name in n8n | Runs |
|------|-------------|------|
| `workflow-health-monitor.json` | Homelab - Health Monitor & Auto-Remediation | Every 5 minutes |
| `workflow-ai-diagnosis.json` | Homelab - AI Diagnosis & Alert | When the health monitor calls it |
| `workflow-watchdog.json` | Homelab - n8n Self-Watchdog | Every minute |
| `workflow-chat-agent.json` | Homelab - Chat Agent | On a Telegram message, if you switch it on |

---

## What each one does

**Health monitor**

1. Takes a snapshot over SSH: container status, the NFS mount and the state saved last time.
2. Checks over HTTP: Proxmox, VM 100, the NAS, the internet, the router, Nginx Proxy Manager, Pi-hole and n8n.
3. Compares the two and saves the new state.
4. Restarts or recreates containers, remounts NFS or starts the VM. Calls the AI diagnosis for anything that stays
   down, and sends a message when something is back.

**AI diagnosis** gets the last 40 log lines of each service that stays down. Claude Haiku names the likely cause and the
steps to fix it, and the answer goes to Telegram.

**Self-watchdog** asks n8n's own `/healthz` page. The first two failures restart n8n and send a message. After that it
only sends a message.

**Chat agent** (Claude Sonnet through OpenRouter) has six tools: container status, container logs, restart a container,
disk, memory and internet, list or clear incidents, and check, start, stop or reboot the VM.

---

## Prerequisites

### Credentials needed in n8n

| Credential | Type | Used by |
|------------|------|---------|
| SSH login for the Docker host | sshPassword, or a key | Health Monitor, AI Diagnosis, Watchdog |
| Telegram Bot (Claude) | telegramApi | AI Diagnosis, Chat Agent |
| Anthropic | anthropicApi | AI Diagnosis (Claude Haiku) |
| OpenRouter | openRouterApi | Chat Agent (Claude Sonnet) |

### Infrastructure requirements

- Docker socket mounted at `/var/run/docker.sock` in the n8n container
- NAS NFS mounted at `/mnt/nas` on the Docker host
- State file location: `/mnt/nas/n8n/homelab-state.json` (auto-created)
- SSH access from n8n host to Docker host
- Proxmox API reachable at `https://YOUR_PROXMOX_IP:8006`

---

## Setup Notes

### Importing workflows

1. In n8n: **Settings → Import Workflow** → select each JSON file
2. Set credentials on each node that has `YOUR_CREDENTIAL_ID`
3. Replace all placeholder values:
   - `YOUR_PROXMOX_IP` → your Proxmox host IP
   - `YOUR_SERVER_IP` → your Docker host IP
   - `YOUR_NAS_IP` → your NAS IP
   - `YOUR_ROUTER_IP` → your router/gateway IP
   - `YOUR_CHAT_ID` → your Telegram chat ID
   - `YOUR_PROXMOX_USER`, `YOUR_PASSWORD` → a Proxmox user that may only see and start this one machine
   - `YOUR_TELEGRAM_BOT_TOKEN` → your Telegram bot token (in the Watchdog HTTP nodes)

### Link the Health Monitor to the AI Diagnosis

The Health Monitor's `Execute Workflow B` node calls the AI Diagnosis workflow by ID. After importing, put the new ID of `workflow-ai-diagnosis.json` there, in place of `YOUR_AI_DIAGNOSIS_WORKFLOW_ID`.

### Check the service list before you switch it on

The Health Monitor restarts every container on its list that it can't see running. Edit the list in its `Evaluate Health Data` node so that the names and folders match your own, and run it once by hand. If it reports everything as down, the SSH login or the snapshot command is failing: fix that first.

### Chat Agent Docker socket

The n8n container needs the Docker socket mounted to use the status/logs/restart tools:
```yaml
volumes:
  - /var/run/docker.sock:/var/run/docker.sock
```

### Watchdog uses raw HTTP (not Telegram node)

The Self-Watchdog sends alerts via direct Telegram Bot API HTTP calls (not the n8n Telegram node). This is intentional — if n8n is unhealthy, it still needs to be able to fire a Telegram alert without depending on n8n credentials.

---

## State file format

The health monitor reads and writes `/mnt/nas/n8n/homelab-state.json`:
```json
{
  "incidents": {
    "container-name": {
      "status": "down",
      "retries": 2,
      "firstSeen": "2026-02-25T03:00:00.000Z",
      "tier": "critical",
      "composePath": "/home/user/homelab/docker/infrastructure/nginx-proxy-manager"
    }
  }
}
```

Use the Chat Agent's `manage_incidents` tool (say "clear incident for nextcloud") to reset an incident and let the monitor retry.
