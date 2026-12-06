# 🛡️ Lab 01 — OPNsense VLAN Segmentation & DHCP Migration

![Category](https://img.shields.io/badge/Category-Network_Security-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square)
![MITRE](https://img.shields.io/badge/MITRE_ATT%26CK-TA0008_Lateral_Movement-red?style=flat-square)
![Date](https://img.shields.io/badge/Date-2026--05--24-lightgrey?style=flat-square)

> [!NOTE]
> **TL;DR & Skills Demonstrated**
> - Segmented a flat home network into isolated **802.1Q VLANs** (`VLAN_SERVEURS`, `VLAN_PERSONNEL`, `LAN`) on OPNsense + managed switch.
> - Diagnosed a 5-hour **KEA DHCPv4** lease failure across VLANs and restored service reliability by migrating back to **ISC DHCPv4**.
> - Enforced **Default Deny** inter-VLAN policies to mitigate lateral movement (`TA0008`) toward the Proxmox hypervisor.

---

## 🕸️ Architecture & VLAN Allocation

<div align="center">
  <img src="../../../assets/opnsense-dashboard-vlans.jpg" alt="OPNsense VLAN Dashboard" width="85%"/>
  <br/>
  <sub><i>OPNsense live dashboard showing segmented interfaces and firewall rule distribution</i></sub>
</div>

```mermaid
flowchart LR
    OPN["🔥 OPNsense (Protectli)"] -->|"802.1Q Trunk"| SW["🔀 Managed Switch"]
    SW -->|"VLAN 10 · 192.168.10.0/24"| SRV["🖥️ VLAN_SERVEURS<br/>Proxmox VE · NAS · Containers"]
    SW -->|"VLAN 20 · 192.168.20.0/24"| PERS["💻 VLAN_PERSONNEL<br/>Daily Workstations"]
    SW -->|"LAN · 192.168.196.0/24"| MGMT["🛡️ LAN Management<br/>Admin Node (Arch Linux)"]

    PERS -.->|"❌ Blocked by Default Deny"| SRV
```

| Interface / VLAN | Subnet | Gateway | Purpose |
| :--- | :--- | :--- | :--- |
| `WAN` | `192.168.1.0/24` | `192.168.1.1` | Upstream ISP router (Double NAT, `192.168.1.15`) |
| `LAN` | `192.168.196.0/24` | `192.168.196.1` | Dedicated administrative access |
| `VLAN_SERVEURS` | `192.168.10.0/24` | `192.168.10.1` | Proxmox VE (`192.168.10.10`), NAS, VMs &amp; containers |
| `VLAN_PERSONNEL` | `192.168.20.0/24` | `192.168.20.1` | Isolated daily-use devices |

---

## 🛠️ Environment

| Component | Details |
| :--- | :--- |
| **Perimeter Firewall** | Protectli Vault running OPNsense |
| **Switching** | Managed L2 switch with IEEE 802.1Q VLAN tagging |
| **Hypervisor** | Proxmox VE (`192.168.10.10`) |
| **Admin Workstation** | Arch Linux (Main PC) |
| **DHCP Engines Tested** | KEA DHCPv4 (Next-Gen) → ISC DHCPv4 (Legacy) |

---

## 🚀 Implementation Steps

1. **802.1Q Switch Trunking:** Configured tagged VLAN ports on the managed switch to separate server/hypervisor traffic from personal devices.
2. **OPNsense VLAN Interfaces:** Created `VLAN_SERVEURS` (`192.168.10.1/24`) and `VLAN_PERSONNEL` (`192.168.20.1/24`) on the trunked LAN parent interface.
3. **DHCP Provisioning &amp; Migration:** Initially enabled KEA DHCPv4 on the new VLANs; after clients failed to obtain leases, isolated the issue to KEA and migrated to **ISC DHCPv4**.
4. **Access Control:** Configured explicit allow rules from the designated management node to the Proxmox VE WebGUI (`8006/TCP`) and OPNsense WebGUI, blocking unauthorized inter-VLAN traffic.

---

## 🐛 Troubleshooting & Pitfalls

| Issue | Root Cause | Resolution |
| :--- | :--- | :--- |
| Clients on new VLANs failed to receive DHCP IP leases (5h debug) | Instability/bugs in OPNsense's KEA DHCPv4 implementation on VLAN interfaces | Disabled KEA DHCPv4 and reverted to **ISC DHCPv4**; leases were issued immediately |
| Unclear whether failure was L2 switching or L3/DHCP | Needed to isolate broadcast vs routing behavior | Ran cross-VLAN ICMP tests and verified 802.1Q tags before switching DHCP daemons |

---

## 📌 Key Takeaways

> [!WARNING]
> **Security Rule — Never Leave Inter-VLAN Rules "Allow All" Temporarily**
> Leaving `allow any` rules active between VLANs while configuring external access or domains neutralizes network segmentation and exposes Proxmox/OPNsense management planes to lateral movement. Always enforce **Default Deny** from Day 1 and add explicit least-privilege allow rules only for your management IP.

* **Operational Stability:** New/next-gen daemons (like KEA DHCPv4) should be validated in isolation before relying on them for core network provisioning.

---
[← Back to Homelab Experiments](../README.md)
