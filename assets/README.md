# 🎨 Documentation Assets & Media

Centralized storage for sanitized screenshots, hardware photos, and architecture diagrams used across the repository.

## 📸 Asset Inventory

| File | Description | Used In |
| :--- | :--- | :--- |
| [`homelab-rack.jpg`](./homelab-rack.jpg) | Physical mini-rack (Protectli, Proxmox Mini PC, Switch, NAS) | [Root README](../README.md), [Infrastructure](../infrastructure/README.md) |
| [`opnsense-dashboard-vlans.jpg`](./opnsense-dashboard-vlans.jpg) | Sanitized OPNsense VLAN &amp; firewall policy dashboard | [Root README](../README.md), [Lab 01](../writeups/Homelab-Experiments/01-OPNsense-VLAN-Segmentation-DHCP-Migration/README.md) |
| [`wireguard-wol-flow.jpg`](./wireguard-wol-flow.jpg) | WireGuard + Wake-on-LAN remote mobility flow | [Lab 03](../writeups/Homelab-Experiments/03-WireGuard-Full-Tunnel-WoL/README.md) |
| [`wazuh-endpoints-opnsense-active.png`](./wazuh-endpoints-opnsense-active.png) | Wazuh Endpoints showing `OPNsense.interne` (`192.168.10.1`, FreeBSD) `active` | [Lab 06](../writeups/Homelab-Experiments/06-Wazuh-SIEM-OPNsense-Suricata/README.md) |
| [`wazuh-discover-opnsense-logs.jpg`](./wazuh-discover-opnsense-logs.jpg) | Wazuh Discover live OPNsense `filterlog` &amp; `syscheck` events | [Root README](../README.md), [Lab 06](../writeups/Homelab-Experiments/06-Wazuh-SIEM-OPNsense-Suricata/README.md) |
| [`opnsense-wazuh-agent-config.png`](./opnsense-wazuh-agent-config.png) | OPNsense Wazuh Agent advanced settings (`192.168.10.16:1514`, Suricata) | [Root README](../README.md), [Lab 06](../writeups/Homelab-Experiments/06-Wazuh-SIEM-OPNsense-Suricata/README.md) |
| [`opnsense-wazuh-ossec-logs.jpg`](./opnsense-wazuh-ossec-logs.jpg) | OPNsense `ossec.log` recovery (`ERROR 1216` → `INFO 4102 Connected`) | [Lab 06](../writeups/Homelab-Experiments/06-Wazuh-SIEM-OPNsense-Suricata/README.md) |

## 📋 Media Standards

1. **Optimization:** Compress images before committing to avoid repository bloat.
2. **Naming:** Use lowercase `kebab-case` filenames.
3. **OPSEC:** Sanitize all public IPs, hostnames, API keys, and credentials before committing.

---
[← Back to Repository Root](../README.md)
