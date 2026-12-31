# Machines in detail

`VM` is a full virtual machine. `CT` is a lighter Linux container (LXC).

## VM 100: main-ubuntu-desktop

The Docker machine. Nearly everything in this repo runs here.

| Setting | Value |
|---------|-------|
| Status | Running, starts with the server |
| System | Ubuntu 24.04 |
| CPU | 6 cores, host type, pinned by the hook script `vm100-cpupin.sh` |
| Memory | 32 GB, no ballooning |
| Machine type | q35 |
| Boot disk | 500 GB on nvme-data (virtio-scsi, iothread, discard) |
| Data disk | 1 TB on nvme-data, mounted at `/mnt/nvme` |
| Network | virtio on vmbr0 |
| GPU | Nvidia Quadro P2200, passed through |
| Guest agent | On |

## VM 101: windows11

Stopped. Its disk was lost with the first NVMe drive, so it needs a reinstall. 8 cores, 32 GB memory, UEFI, TPM 2.0.

## VM 102: cachyos

Stopped. Its disk was lost too. 8 cores, 16 GB memory.

## VM 103: windows

| Setting | Value |
|---------|-------|
| Status | Running, starts with the server |
| CPU | 8 cores, host type |
| Memory | 32 GB |
| Firmware | UEFI, TPM 2.0 |
| Boot disk | 500 GB on nvme-data (virtio-scsi, iothread, discard) |
| Network | virtio on vmbr0 |

## VM 105: main-ubuntu-desktop (template)

An older copy of VM 100, kept as a template. 6 cores, 16 GB memory, 100 GB disk on the NAS.

## VM 110: truenas

A storage server inside a virtual machine. TrueNAS gets the whole RAID card, so the drives belong to it and not to
Proxmox.

| Setting | Value |
|---------|-------|
| Status | Running, starts with the server |
| System | TrueNAS SCALE |
| CPU | 4 cores, host type |
| Memory | 16 GB |
| Machine type | q35, UEFI |
| System disk | 32 GB on nvme-data |
| Network | virtio on vmbr0 |
| Passed through | Dell PERC H710 RAID card |
| Shares used by VM 100 | 5.4 TB (`tank`) and 3.6 TB (`storage`), over NFS |

What it took to pass the RAID card through:

- IOMMU on, with `intel_iommu=on iommu=pt` in GRUB.
- The `megaraid_sas` driver blacklisted on the Proxmox host, and the card bound to `vfio-pci`.
- The drive set up as a single-disk RAID 0 volume with `storcli`. Before that, TrueNAS couldn't see it.


## CT 104: tailscale-bridge

Runs Tailscale and offers a route into the home network, so a phone or laptop elsewhere can reach it.

| Setting | Value |
|---------|-------|
| Status | Running, starts with the server |
| CPU | 1 core |
| Memory | 512 MB, plus 512 MB swap |
| Disk | 8 GB on local-lvm |
| Special | Access to the host's TUN device, which a VPN needs |

## CT 107: ollama-cpu

A second Ollama server for models too large for the GPU. Open WebUI on VM 100 lists it next to the GPU one.

| Setting | Value |
|---------|-------|
| Status | Running, starts with the server |
| System | Ubuntu 24.04, unprivileged, nesting on |
| CPU | 16 cores: `lxc.cgroup2.cpuset.cpus: 0-15`, one thread on each of the 16 physical cores. This tested fastest |
| Memory | 48 GB, plus 2 GB swap |
| Disk | 150 GB on nvme-data |
| Service | Ollama, from the official installer, run by systemd |
| Settings | `/etc/systemd/system/ollama.service.d/override.conf` |
| Models | One 35B and one 30B model, both Q4_K_M |

Only one model is held in memory at a time (`OLLAMA_MAX_LOADED_MODELS=1`). These processors have no AVX2, so Ollama
uses its AVX build.
