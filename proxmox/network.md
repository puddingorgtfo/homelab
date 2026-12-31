# Network

## Proxmox host

One bridge carries every machine. It can handle VLANs. The other three ports are free.

```
# /etc/network/interfaces

auto lo
iface lo inet loopback

iface nic0 inet manual
iface nic1 inet manual
iface nic2 inet manual
iface nic3 inet manual

auto vmbr0
iface vmbr0 inet dhcp
    bridge-ports nic0
    bridge-stp off
    bridge-fd 0
    bridge-vlan-aware yes
    bridge-vids 2-4094
```

## Layout

```
Internet
  └── Router
        ├── Proxmox host (vmbr0)
        │     ├── VM 100: Docker machine
        │     │     ├── Cloudflare Tunnel (brings in outside web traffic)
        │     │     ├── Pi-hole (DNS)
        │     │     ├── Nginx Proxy Manager (sends each address to its container)
        │     │     └── the other containers
        │     ├── VM 103: Windows
        │     ├── VM 110: TrueNAS
        │     ├── CT 104: Tailscale (VPN route into the home network)
        │     └── CT 107: Ollama on the CPU
        └── QNAP NAS (NFS)
```

## Inside Docker

Services that need a web address join one shared Docker network, `npm_default`, and Nginx Proxy Manager reaches
them there by container name. Databases stay on a private network of their own stack.
