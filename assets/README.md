# 🎨 Documentation Assets & Media

Centralized storage for sanitized screenshots, hardware photos, and architecture diagrams used across the repository.

## 📸 Asset Inventory

| File | Description | Used In |
| :--- | :--- | :--- |
| [`homelab-rack.jpg`](./homelab-rack.jpg) | Physical mini-rack (Protectli, Proxmox Mini PC, Switch, NAS) | [Root README](../README.md), [Infrastructure](../infrastructure/README.md) |
| [`opnsense-dashboard-vlans.jpg`](./opnsense-dashboard-vlans.jpg) | Sanitized OPNsense VLAN &amp; firewall policy dashboard | [Root README](../README.md), [Lab 01](../writeups/Homelab-Experiments/01-OPNsense-VLAN-Segmentation-DHCP-Migration/README.md) |
| [`wireguard-wol-flow.jpg`](./wireguard-wol-flow.jpg) | WireGuard + Wake-on-LAN remote mobility flow | [Lab 03](../writeups/Homelab-Experiments/03-WireGuard-Full-Tunnel-WoL/README.md) |

## 📋 Media Standards

1. **Optimization:** Compress images before committing to avoid repository bloat.
2. **Naming:** Use lowercase `kebab-case` filenames.
3. **OPSEC:** Sanitize all public IPs, hostnames, API keys, and credentials before committing.

---
[← Back to Repository Root](../README.md)
