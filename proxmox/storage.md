# Storage

## Disks in the server

| Disk | Size | Used for |
|------|------|----------|
| SATA SSD | 250 GB | Proxmox itself, and the Tailscale container |
| NVMe (WD Black SN850X) | 4 TB | Every other machine |

## Proxmox storage pools

| Name | Type | Where | Size | Used for |
|------|------|-------|------|----------|
| local | Directory | SSD | 66 GB | ISO files, templates, scripts |
| local-lvm | LVM-thin | SSD | 152 GB | Tailscale container |
| nvme-data | Directory | NVMe | 3.6 TB, 20% used | Machine disks |
| qnap-nfs | NFS | NAS | 26 TB, 30% used | Backups, ISO files, the VM 105 template |

## Disks per machine

| Machine | Boot disk | Second disk |
|---------|-----------|-------------|
| 100 main-ubuntu-desktop | 500 GB on nvme-data | 1 TB on nvme-data |
| 101 windows11 | lost | |
| 102 cachyos | lost | |
| 103 windows | 500 GB on nvme-data | |
| 104 tailscale-bridge | 8 GB on local-lvm | |
| 105 template | 100 GB on qnap-nfs | |
| 107 ollama-cpu | 150 GB on nvme-data | |
| 110 truenas | 32 GB on nvme-data | drives on the PERC H710 card, passed through |

## Mounts inside VM 100

| Source | Mount | Size | Used for |
|--------|-------|------|----------|
| Boot disk | `/` | 492 GB | System, Docker images and volumes |
| Second disk | `/mnt/nvme` | 984 GB | n8n, media server database |
| `<NAS_IP>:/<NAS_EXPORT>` | `/mnt/nas` | 26 TB | App data, photos, documents, media |
| `<TRUENAS_IP>:/mnt/tank` | `/mnt/truenas` | 5.4 TB | SFTPGo uploads |
| `<TRUENAS_IP>:/mnt/storage/data` | `/mnt/truenas_storage` | 3.6 TB | Free |

The network mounts use `nofail` and `x-systemd.automount`, so VM 100 still boots when a NAS is off. The full file
is in [system/fstab](../system/fstab).

**Keep databases off NFS.** SQLite and PostgreSQL files stall or get damaged on a network mount under load. New
stacks keep their database in a Docker volume or on `/mnt/nvme`.

## Backups

A Proxmox job copies VM 100 to `qnap-nfs` every Sunday (snapshot mode, zstd) and keeps the last three.
Windows, TrueNAS and the CPU-only AI container have one-off backups. The steps to restore one are in the
[rebuild guide](../HOMELAB-DISASTER-RECOVERY.md).

## History

| Date | Event |
|------|-------|
| January 2026 | A power surge killed the first NVMe drive. VM 100's data moved to the NAS |
| March 2026 | New 4 TB NVMe drive. VM 100 moved onto it. TrueNAS added |
| December 2026 | Second Ollama added, running on the CPU |
