# 🕸️ Network Topology & VLANs

Physical and logical segmentation enforced by the Protectli OPNsense firewall and 802.1Q managed switch.

<div align="center">
  <img src="../../assets/opnsense-dashboard-vlans.jpg" alt="OPNsense VLAN Dashboard" width="85%"/>
  <br/>
  <sub><i>Live OPNsense interface &amp; firewall policy distribution</i></sub>
</div>

---

## 📋 VLAN Allocation

| Interface / VLAN | Subnet | Gateway | Purpose |
| :--- | :--- | :--- | :--- |
| `WAN` | `192.168.1.0/24` | `192.168.1.1` | Upstream ISP router (Double NAT, `192.168.1.15`) |
| `LAN` | `192.168.196.0/24` | `192.168.196.1` | Dedicated administrative access |
| `VLAN_SERVEURS` | `192.168.10.0/24` | `192.168.10.1` | Proxmox VE (`192.168.10.10`), NAS, Wazuh SIEM Docker VM |
| `VLAN_PERSONNEL` | `192.168.20.0/24` | `192.168.20.1` | Isolated daily-use workstations |
| `VLAN_LAB` (`vlan03` / `opt3`, Tag `30`) | `192.168.30.0/24` | `192.168.30.1` | Isolated KVM rootkit-testing sandbox (`illusion-lab`: `192.168.30.10`) — strict egress to Wazuh `TCP/1514-1515` only ([Lab 07](../../writeups/Homelab-Experiments/07-VLAN-LAB-Rootkit-Sandbox-Wazuh/README.md)) |
| `wg0` (WireGuard) | `10.8.0.0/24` | `10.8.0.1` | Full-tunnel remote access VPN |

<details>
<summary>🗂️ Legacy Topology Diagram (2026-05-10)</summary>

![Legacy Homelab Network Diagram](./network-diagram.png)

</details>

---
[← Back to Infrastructure](../README.md)
