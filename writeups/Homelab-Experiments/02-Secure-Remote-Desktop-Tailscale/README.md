# 🖥️ Lab 02 — Secure Linux Remote Desktop via Tailscale

![Category](https://img.shields.io/badge/Category-Zero_Trust_Remote_Access-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square)
![MITRE](https://img.shields.io/badge/MITRE_ATT%26CK-T1133_External_Remote_Services-red?style=flat-square)
![Date](https://img.shields.io/badge/Date-2026--06--07-lightgrey?style=flat-square)

> [!NOTE]
> **TL;DR & Skills Demonstrated**
> - Enabled native **Wayland RDP** on a Linux workstation without exposing `3389/TCP` to the WAN.
> - Evaluated and rejected public reverse-proxying of raw RDP (`MITRE T1133`) in favor of a **Tailscale** Zero-Trust overlay.
> - Preserved strict **OPNsense inter-VLAN isolation** between `VLAN_SERVEURS` (Proxmox) and `VLAN_PERSONNEL` (workstation).

---

## 🕸️ Architecture & Threat Model

```mermaid
flowchart LR
    Ext["🌍 Remote Client"] -->|"❌ Rejected: WAN Port 3389 / Cloudflare"| WAN["🔥 OPNsense WAN<br/>(Sealed)"]
    Ext -->|"✅ Encrypted Mesh (Tailscale)"| TS["🔐 Tailscale Overlay"]
    TS -->|"Local 3389/TCP (Wayland RDP)"| WS["💻 Linux Workstation<br/>(VLAN_PERSONNEL)"]
    PVE["🖥️ Proxmox VE<br/>(VLAN_SERVEURS)"] -.->|"❌ Blocked by VLAN Policy"| WS
```

---

## 🛠️ Environment

| Component | Details |
| :--- | :--- |
| **Target OS** | Linux Workstation (Wayland display server) |
| **Remote Protocol** | Native RDP Server (`3389/TCP` local) |
| **Overlay VPN** | Tailscale (Zero-Trust Mesh) |
| **Firewall / Segmentation** | OPNsense + 802.1Q VLANs |

---

## 🚀 Implementation Steps

1. **Local Wayland RDP Setup:** Enabled the native RDP server in Linux system settings under Wayland and created a dedicated remote-access user group/account bound to `3389/TCP`.
2. **VLAN Constraint Validation:** Confirmed that existing OPNsense firewall policies intentionally block routing from `VLAN_SERVEURS` (Proxmox) to `VLAN_PERSONNEL` (workstation).
3. **Threat Modeling (`T1133`):** Evaluated exposing RDP via Cloudflare/WAN; rejected due to brute-force and RCE risks on raw RDP endpoints.
4. **Tailscale Overlay Deployment:** Installed and authenticated Tailscale on both the workstation and remote client, establishing an encrypted point-to-point tunnel without opening any WAN ports or relaxing VLAN rules.

---

## 🐛 Troubleshooting & Pitfalls

| Issue | Root Cause | Resolution |
| :--- | :--- | :--- |
| Proxmox-hosted jump/container could not reach workstation RDP | Strict OPNsense inter-VLAN isolation blocks `VLAN_SERVEURS` → `VLAN_PERSONNEL` | Kept VLAN isolation intact and used Tailscale overlay instead of punching holes in the firewall |
| Risk of exposing `3389/TCP` externally | Raw RDP over WAN is a primary initial-access vector (`T1133`) | Eliminated WAN exposure completely; RDP is only reachable inside the authenticated Tailscale mesh |

---

## 📌 Key Takeaways

* **Segmentation Validation:** Routing failure between Proxmox and the workstation proved the VLAN isolation rules work as designed.
* **Zero-Trust over Perimeter Exposure:** Overlay networks (Tailscale) or perimeter VPNs (WireGuard) are vastly safer than exposing raw TCP services through reverse proxies or port forwarding.

---
[← Back to Homelab Experiments](../README.md)
