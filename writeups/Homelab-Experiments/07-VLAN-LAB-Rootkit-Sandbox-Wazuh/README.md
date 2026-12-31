# 🛡️ Lab 07 — Isolated `VLAN_LAB` Rootkit Sandbox & Wazuh Alerting

![Category](https://img.shields.io/badge/Category-Network_Security_%26_Detection-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square)
![MITRE](https://img.shields.io/badge/MITRE_ATT%26CK-TA0008_%2F_T1014-red?style=flat-square)
![Date](https://img.shields.io/badge/Date-2026--12--31-lightgrey?style=flat-square)

> [!NOTE]
> **TL;DR & Skills Demonstrated**
> - Built a strictly isolated **KVM rootkit-testing sandbox** (`illusion-lab`, Ubuntu 24.04) inside a dedicated **`VLAN_LAB` (VLAN `30`, `192.168.30.0/24`)** segment.
> - Migrated **Proxmox VE 9.3** `vmbr0` to **`vlan-aware`** (`vlan_filtering 1`) with **zero downtime** using a hybrid switch port (`PVID 10` untagged + `VLAN 30` tagged) on the **NETGEAR GS308Ev4**.
> - Enforced least-privilege **OPNsense (`opt3` / `vlan03`)** firewall rules using an `RFC1918` alias, toggleable temporary Internet egress (`!RFC1918`), and verified end-to-end **Wazuh custom rule `100101`** (level `10`) delivery with a reproducible `clean-state` snapshot workflow.

---

## 🕸️ Architecture & Isolation Flow

```mermaid
flowchart LR
    OPN["🔥 OPNsense (igb1)<br/>vlan03 · 192.168.30.1/24<br/>opt3: VLAN_LAB"] -->|"Port 1 Trunk<br/>1* · 10T · 20T · 30T"| SW["🔀 NETGEAR GS308Ev4<br/>(Advanced 802.1Q)"]
    SW -->|"Port 2 Hybrid<br/>10* (U) · 30T"| PVE["🖥️ Proxmox VE 9.3<br/>vmbr0 (vlan-aware)"]
    SW -->|"Port 8 Access<br/>20* (U)"| PC["💻 Admin Workstation<br/>192.168.20.10"]

    PVE -->|"tag=30 · KVM"| LAB["🧪 VM 104: illusion-lab<br/>Ubuntu 24.04 · 192.168.30.10/24<br/>Snapshot: clean-state"]
    PVE -->|"untagged (VLAN 10)"| WAZUH["🐳 VM 103: Wazuh SIEM<br/>192.168.10.16"]

    LAB -->|"✅ TCP 1514 / 1515"| WAZUH
    PC -->|"✅ Admin SSH TCP 22"| LAB
    LAB -.->|"❌ Blocked: (self) / RFC1918 / Any"| OPN
    LAB -.->|"❌ Blocked: Proxmox / Servers / LAN"| PVE
    LAB -.->|"❌ Blocked: VLAN_PERSONNEL"| PC
```

### Why KVM (Never LXC) for Rootkit Testing

- **Dedicated Linux Kernel:** An LXC container shares the Proxmox host kernel. A faulty eBPF experiment, kernel module bug, or rootkit PoC could panic or compromise the entire hypervisor.
- **Snapshot & Rollback:** KVM provides full disk snapshots (`qm snapshot` / `qm rollback`), allowing deterministic resets to `clean-state` after every test run.

---

## 🛠️ Environment & Switch Port Matrix

| Component | Details |
| :--- | :--- |
| **Perimeter Firewall** | Protectli Vault — OPNsense `26.7` (`igb1` parent, `vlan03` → `opt3` `VLAN_LAB`, `192.168.30.1/24`) |
| **Managed Switch** | **NETGEAR GS308Ev4** (`FW V1.0.1.3`, Advanced 802.1Q mode, management IP `192.168.0.239` on VLAN 1) |
| **Hypervisor** | **Proxmox VE 9.3** (`192.168.10.10`), `vmbr0` (`bridge-vlan-aware yes`, `bridge-vids 2-4094`) |
| **Sandbox VM** | **VM 104 (`illusion-lab`)** — Ubuntu 24.04 LTS, kernel `6.8` with BTF (`/sys/kernel/btf/vmlinux`), `cpu: host`, `tag=30`, static `192.168.30.10/24` |
| **SIEM Target** | **Wazuh v4.14.9** (`192.168.10.16`), custom rules `100100` (level `5`) & `100101` (level `10`) |

### NETGEAR GS308Ev4 Port & VLAN Matrix

| Port | Connected Device | PVID | VLAN `1` (Default) | VLAN `10` (`VLAN_SERVEURS`) | VLAN `20` (`VLAN_PERSONNEL`) | VLAN `30` (`VLAN_LAB`) |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: |
| **1** | OPNsense (`igb1` trunk) | `1` | Untagged | Tagged | Tagged | **Tagged** |
| **2** | Proxmox (`nic0` hybrid) | `10` | — | Untagged | — | **Tagged** |
| **3** | Spare server port | `10` | — | Untagged | — | — |
| **4–7** | Unused | `1` | Untagged | — | — | — |
| **8** | Admin workstation (`192.168.20.10`) | `20` | — | — | Untagged | — |

---

## 🔒 OPNsense Firewall Policy

### `VLAN_LAB` (`opt3` / `vlan03`) — Strict Evaluation Order

| # | Action | Protocol | Source | Destination | Port(s) | Purpose |
| :---: | :---: | :---: | :--- | :--- | :---: | :--- |
| **1** | **Pass** | TCP | `VLAN_LAB net` | `192.168.10.16` | `1514` | Wazuh agent telemetry |
| **2** | **Pass** | TCP | `VLAN_LAB net` | `192.168.10.16` | `1515` | Wazuh agent enrollment |
| **3** | **Pass** *(TEMP)* | TCP/UDP | `VLAN_LAB net` | `!RFC1918` | `53` | Internet DNS (toggle off before rootkit tests) |
| **4** | **Pass** *(TEMP)* | TCP | `VLAN_LAB net` | `!RFC1918` | `443` | Internet HTTPS / Rustup (toggle off before rootkit tests) |
| **5** | **Pass** *(TEMP)* | TCP | `VLAN_LAB net` | `!RFC1918` | `80` | Internet HTTP / APT (toggle off before rootkit tests) |
| **6** | **Block** *(log)* | Any | `VLAN_LAB net` | `(self)` | Any | Block all access to OPNsense (WebUI, SSH, DNS) |
| **7** | **Block** *(log)* | Any | `VLAN_LAB net` | `RFC1918` | Any | Block LAN, `VLAN_SERVEURS`, `VLAN_PERSONNEL`, WireGuard |
| **8** | **Block** *(log)* | Any | `VLAN_LAB net` | `any` | Any | Explicit default deny |

*Alias **`RFC1918`**: `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`.*

### `VLAN_PERSONNEL` (`opt2` / `vlan02`) — Admin Access

- **Pass** `TCP`: `192.168.20.10` → `192.168.30.10` port **`22`** *(Admin PC → `illusion-lab` SSH)*

> [!WARNING]
> **Pre-Test Checklist:** Before compiling or loading third-party rootkit PoCs in `illusion-lab`, disable the 3 **`TEMP:`** rules (`DNS 53`, `HTTPS 443`, `HTTP 80`) in OPNsense so the VM is completely air-gapped except for `TCP 1514/1515` toward Wazuh.

---

## 🚀 Implementation Summary

1. **802.1Q Switch Configuration:** Created a temporary OPNsense IP Alias (`192.168.0.254/24` on `LAN`) to reach the GS308Ev4 (`192.168.0.239`), added VLAN `30` (`VLAN_LAB`) as **Tagged** on Ports `1` and `2` only (keeping all existing VLANs and PVIDs intact), and removed the temporary IP Alias afterward.
2. **OPNsense `opt3` & Rules:** Backed up `/conf/config.xml`, created `vlan03` (tag `30`, parent `igb1`), assigned `opt3` (`192.168.30.1/24`, automatically included in Outbound NAT), created the `RFC1918` alias, and applied the strict ruleset above (verified live with `pfctl -sr`).
3. **Zero-Downtime Proxmox Bridge:** Backed up `/etc/network/interfaces`, enabled `bridge-vlan-aware yes` and `bridge-vids 2-4094` on `vmbr0`, reloaded with `ifreload -a`, confirmed host/VM connectivity remained uninterrupted, then tagged **only VM 104** with `tag=30`.
4. **Guest Networking & Agent Cleanup:** Disabled `cloud-init` network overrides on VM 104, configured static netplan (`192.168.30.10/24`, gateway `192.168.30.1`, public DNS `1.1.1.1` / `9.9.9.9` so `(self)` stays fully blocked), deduplicated a redundant `<localfile>` block for `/var/log/illusion/alerts.json` in `/var/ossec/etc/ossec.conf` (`2 → 1`), and restarted `wazuh-agent`.
5. **Reproducible Baseline Snapshot:** After passing all verification checks (and removing the test alert line), replaced the Proxmox **`clean-state`** snapshot on VM 104.

```bash
# Reset VM 104 to the clean isolated baseline after any rootkit experiment
qm rollback 104 clean-state
```

---

## ✅ End-to-End Verification Matrix

| Source → Target | Flow / Check | Expected | Result |
| :--- | :--- | :---: | :---: |
| `illusion-lab` → `192.168.10.16:1514` | Wazuh telemetry | OPEN | ✅ **OPEN** |
| `illusion-lab` → `192.168.10.16:1515` | Wazuh enrollment | OPEN | ✅ **OPEN** |
| `illusion-lab` → `https://sh.rustup.rs` *(TEMP)* | External HTTPS | HTTP 200 | ✅ **HTTP 200** |
| `illusion-lab` → `192.168.30.1:443` / `:22` | OPNsense gateway | BLOCKED | ✅ **BLOCKED** |
| `illusion-lab` → `192.168.10.1:443` | OPNsense (`VLAN_SERVEURS`) | BLOCKED | ✅ **BLOCKED** |
| `illusion-lab` → `192.168.10.10:8006` / `:22` | Proxmox WebUI & SSH | BLOCKED | ✅ **BLOCKED** |
| `illusion-lab` → `192.168.10.11:22` | Docker Dashboard VM | BLOCKED | ✅ **BLOCKED** |
| `illusion-lab` → `192.168.10.16:22` / `:443` | Wazuh SSH & Dashboard | BLOCKED | ✅ **BLOCKED** |
| `illusion-lab` → `192.168.20.10` | Admin PC (ICMP + SMB `445`) | BLOCKED | ✅ **BLOCKED** |
| `illusion-lab` → `192.168.196.1:443` | OPNsense (`LAN`) | BLOCKED | ✅ **BLOCKED** |
| `192.168.20.10` → `192.168.30.10:22` | Admin SSH | OK | ✅ **OK** |
| `/var/log/illusion/alerts.json` → Wazuh | Rule `100101` (level `10`) | 1 alert | ✅ **1 alert (`agent.ip: 192.168.30.10`)** |

---

## 🐛 Troubleshooting & Key Takeaways

| Challenge | Root Cause | Resolution |
| :--- | :--- | :--- |
| Switching `vmbr0` to `vlan-aware` risked cutting Proxmox access | Existing VMs and Proxmox management run untagged on VLAN `10` | Kept switch Port 2 **hybrid** (`PVID 10` untagged + `VLAN 30` tagged) and applied with `ifreload -a` |
| Switch UI (`192.168.0.239`) unreachable from `VLAN_PERSONNEL` | Switch management resides on VLAN `1` in a separate `/24` | Added temporary OPNsense IP Alias `192.168.0.254/24` on `LAN`, applied VLAN `30`, then deleted the alias |
| Duplicate JSON alert risk in Wazuh | `/var/log/illusion/alerts.json` was referenced twice in `ossec.conf` | Removed the duplicate `<localfile>` block and confirmed exactly `1` rule `100101` alert fired |
| GS308Ev4 `maximum number of sessions` lockout | Embedded switch caps concurrent HTTP sessions with slow expiry | Rebooted switch cleanly and performed all API calls within one session followed by `POST /logout.cgi` |

---

**Related Project:** [Illusion — Linux Rootkit & Anomaly Detector (V1)](../../Custom-Projects/01-Illusion-Rootkit-Detector/README.md)

---
[← Back to Homelab Experiments](../README.md)
