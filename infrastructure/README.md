# 🏗️ Infrastructure Overview

Foundational hardware, network segmentation, and virtualization layers powering the homelab.

<div align="center">
  <img src="../assets/homelab-rack.jpg" alt="Homelab Physical Mini-Rack" width="55%"/>
  <br/>
  <sub><i>Physical Mini-Rack: Protectli Vault (OPNsense), Proxmox Mini PC, Managed Switch, and NAS</i></sub>
</div>

---

## 🖥️ Hardware & Core Stack

| Layer | Component | Role |
| :--- | :--- | :--- |
| **Perimeter Firewall** | Protectli Vault (OPNsense) | Routing, stateful firewalling, Suricata IDS, Unbound Split-DNS, WireGuard VPN, Wazuh Agent |
| **Switching** | Managed L2 Switch | IEEE 802.1Q VLAN trunking and physical port isolation |
| **Hypervisor** | Mini PC (Proxmox VE 8.x) | Hosts Ubuntu Docker VM (Wazuh SIEM, Nginx Proxy Manager), Kali/Debian VMs, and Terraform LXCs |
| **Storage** | Dedicated NAS | Shared backups and media/lab storage on `VLAN_SERVEURS` |

---

## 📂 Subdirectories

| Directory | Contents |
| :--- | :--- |
| [`./networks/`](./networks/README.md) | VLAN allocation table, Mermaid topology, and OPNsense dashboard telemetry |
| [`./proxmox-configs/`](./proxmox-configs/README.md) | Proxmox VE 8.x management plane, bridge (`vmbr0`), ACME TLS, and IaC target notes |
| [`./terraform/k3s-cluster/`](./terraform/k3s-cluster/README.md) | *(Upcoming blueprint — not deployed yet)* Terraform (`bpg/proxmox`) for 3 Debian 12 K3s VMs |
| [`./ansible/`](./ansible/README.md) | *(Upcoming blueprint — not deployed yet)* Ansible roles for OS hardening, K3s, and Wazuh |

---
[← Back to Repository Root](../README.md)
