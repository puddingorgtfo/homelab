# Proxmox host

The physical server. It runs [Proxmox VE](https://www.proxmox.com/), which splits it into virtual machines and
lighter Linux containers (LXC).

## Hardware

| Component | Details |
|-----------|---------|
| Server | Dell PowerEdge T620 |
| CPU | 2x Intel Xeon E5-2640 v2 (16 cores, 32 threads) |
| Memory | 128 GB DDR3 ECC |
| Boot disk | 250 GB SATA SSD |
| Machine disks | 4 TB NVMe drive (WD Black SN850X) |
| GPU | Nvidia Quadro P2200, 5 GB, passed through to VM 100 |
| RAID card | Dell PERC H710, passed through to VM 110 |
| Network | 4 gigabit ports, one in use |
| NAS | QNAP, 26 TB, over NFS |

## Machines

| ID | Name | Type | Status | Resources |
|----|------|------|--------|-----------|
| 100 | main-ubuntu-desktop | VM | Running | 6 cores, 32 GB memory, 500 GB + 1 TB disks |
| 101 | windows11 | VM | Stopped, disk lost | 8 cores, 32 GB memory |
| 102 | cachyos | VM | Stopped, disk lost | 8 cores, 16 GB memory |
| 103 | windows | VM | Running | 8 cores, 32 GB memory, 500 GB disk |
| 104 | tailscale-bridge | LXC | Running | 1 core, 512 MB memory, 8 GB disk |
| 105 | main-ubuntu-desktop | Template | Not running | 6 cores, 16 GB memory, 100 GB disk |
| 107 | ollama-cpu | LXC | Running | 16 cores, 48 GB memory, 150 GB disk |
| 110 | truenas | VM | Running | 4 cores, 16 GB memory, 32 GB disk |

The two lost disks were on an NVMe drive that a power surge killed in January 2026.

## More

- [vm-inventory.md](vm-inventory.md): each machine in detail
- [storage.md](storage.md): disks, storage pools and backups
- [network.md](network.md): bridge and network layout
