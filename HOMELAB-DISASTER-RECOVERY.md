# Rebuilding the homelab

What to do when something big breaks. Find your case below and follow it from the top.
Checked against the running system in December 2026.

## What is backed up

| What | Where the copy is |
|------|-------------------|
| The whole Docker machine (VM 100), both disks: containers, volumes, databases, settings, Portainer stacks | NAS, every Sunday, last three kept |
| The other machines (Windows, TrueNAS, the CPU-only AI container) | NAS, one-off copies made by hand |
| Compose files, workflows and these docs | Git |

Files that live on the NAS itself are not part of the machine backup, so back those up separately.
The Proxmox settings that matter are written down under [If the server breaks](#if-the-server-breaks).

## What you need first

1. The NAS switched on and reachable, because the machine backups are there.
2. Your logins. The password manager runs on the machine you may be rebuilding, but a Bitwarden app that is
   signed in on a phone or laptop keeps a copy you can read offline.
3. A USB stick with the Proxmox VE installer, if the server itself is gone.

## If the Docker machine breaks

The server and the NAS still work, but VM 100 won't start or its data is damaged.

1. On the Proxmox server, find the newest backup:

   ```bash
   ls -t /mnt/pve/qnap-nfs/dump/vzdump-qemu-100-*.vma.zst | head -3
   ```

2. Restore it under a new number, so the broken machine stays as it is until you are sure you don't need it.
   Making this backup takes about an hour and a half, so expect the restore to take a while too.

   ```bash
   qm stop 100
   qmrestore /mnt/pve/qnap-nfs/dump/<BACKUP_FILE> 120 --storage nvme-data
   qm start 120
   ```

   Never run both at once. They share a graphics card and a network address.

3. On the restored machine, check that the disks are there and the containers came back:

   ```bash
   df -h / /mnt/nvme /mnt/nas
   docker ps --format 'table {{.Names}}\t{{.Status}}'
   ```

4. Anything saved on the machine since the last Sunday is gone. Files on the NAS are not affected.

Until Pi-hole is back, devices that use it for DNS can't open websites. Set their DNS to `1.1.1.1` for now.

## If the server breaks

1. Install Proxmox VE on the boot SSD.
2. Set up what no backup holds:

   | Setting | Value |
   |---------|-------|
   | Kernel options, so cards can be handed to machines | `intel_iommu=on iommu=pt` in `/etc/default/grub`, then `update-grub` |
   | Modules to load | `vfio`, `vfio_iommu_type1`, `vfio_pci` in `/etc/modules` |
   | Drivers the server must leave alone | `nouveau`, `nvidiafb`, `megaraid_sas` blacklisted in `/etc/modprobe.d/` |
   | Cards to reserve | `options vfio-pci ids=...` with the IDs of the graphics and RAID cards from `lspci -nn` |
   | Storage `nvme-data` | Type: directory, on the 4 TB NVMe drive |
   | Storage `qnap-nfs` | Type: NFS, on the NAS, for backups, ISO files and disk images |
   | Backup job | VM 100, Sundays, snapshot mode, zstd, keep the last three |

3. Restore VM 100 as above, this time as number 100, then the other machines.
4. If VM 100 won't start, two settings may point at things that are gone. Remove them, get it running, and add
   them back later:

   ```bash
   qm set 100 --delete hookscript    # the CPU pinning script in /var/lib/vz/snippets
   qm set 100 --delete hostpci0      # the graphics card, if its slot changed
   ```

[proxmox/](proxmox/) has the full list of machines, disks and network settings.

## If the NAS breaks

The Docker machine still starts without it, but everything that keeps its data there stops working: photos,
documents, the password vault, Nextcloud files and the AI models. When the NAS is back:

```bash
sudo mount -a
mountpoint /mnt/nas
docker ps --filter status=restarting --filter status=exited
```

Restart the containers that use it, for example `docker restart immich-immich-server-1 paperless-web vaultwarden`.

## If one service breaks

```bash
docker logs --tail 50 <CONTAINER>
docker compose up -d        # in the service's folder
```

If an update broke it, put the last version that worked in the `image:` line and run `docker compose up -d` again.
Some stacks were made in Portainer. Change those there, under Stacks.

## Check now and then

- **Monthly:** the newest backup is less than eight days old, and the NAS has room (`df -h /mnt/nas`).
- **Every few months:** restore the newest backup under a spare number, to be sure it works. Don't start it while the
  live machine is running.
- **After a big change:** update this page.
