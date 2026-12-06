# 🔐 Lab 03 — WireGuard Full-Tunnel VPN & Wake-on-LAN

![Category](https://img.shields.io/badge/Category-VPN_%26_Remote_Access-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square)
![MITRE](https://img.shields.io/badge/MITRE_ATT%26CK-T1133_%2F_T1572-red?style=flat-square)
![Date](https://img.shields.io/badge/Date-2026--07--09-lightgrey?style=flat-square)

> [!NOTE]
> **TL;DR & Skills Demonstrated**
> - Deployed a **WireGuard Full-Tunnel VPN** (`UDP/51820`) on OPNsense behind an ISP router (**Double NAT**).
> - Configured **Hybrid Outbound NAT** and **Unbound Split-DNS** so remote clients resolve internal HTTPS domains seamlessly.
> - Combined WireGuard with **Wake-on-LAN (WoL)** triggered from OPNsense to boot the Arch Linux workstation on demand.

---

## 🕸️ Architecture & Packet Flow

<div align="center">
  <img src="../../../assets/wireguard-wol-flow.jpg" alt="WireGuard and Wake-on-LAN Flow" width="85%"/>
  <br/>
  <sub><i>Remote mobility workflow: WireGuard encrypted tunnel → OPNsense → Wake-on-LAN Magic Packet → Arch Linux PC</i></sub>
</div>

```mermaid
flowchart LR
    Laptop["💻 Remote Laptop<br/>(10.8.0.2/32)"] -->|"UDP/51820 (Curve25519 / ChaCha20)"| ISP["📡 ISP Router (192.168.1.1)<br/>PAT UDP/51820 → 192.168.1.15"]
    ISP -->|"WAN 192.168.1.15"| OPN["🔥 OPNsense (wg0: 10.8.0.1/24)<br/>Hybrid Outbound NAT + Unbound DNS"]
    OPN -->|"Magic Packet (WoL)"| PC["🖥️ Main PC (Arch Linux)<br/>Wakes in < 1 min"]
    OPN -->|"Full-Tunnel Egress"| NET["🌐 Internet / Internal VLANs"]
```

---

## 🛠️ Environment

| Component | Details |
| :--- | :--- |
| **ISP Border Router** | `192.168.1.1` (Dynamic Public IP `<ISP_PUBLIC_IP>`) |
| **OPNsense WAN** | `192.168.1.15` (Behind ISP router — Double NAT) |
| **WireGuard Tunnel Subnet** | `10.8.0.0/24` (Server `wg0`: `10.8.0.1`, Client: `10.8.0.2`) |
| **Cryptography** | WireGuard `UDP/51820` (`Curve25519`, `ChaCha20`, `Poly1305`) |
| **Remote Wake-up** | Wake-on-LAN (WoL) triggered from OPNsense WebGUI |

---

## 🚀 Implementation Steps

1. **Double-NAT Traversal (ISP Router):** Configured Port Forwarding (PAT) on the ISP box: `UDP/51820` external → `192.168.1.15:51820` (OPNsense WAN).
2. **OPNsense WireGuard Instance (`wg0`):** Enabled WireGuard, created instance `wg0` (`10.8.0.1/24`, port `51820`), and registered the remote client's public key.
3. **Firewall Rules:**
   * **WAN Inbound:** `Pass` `UDP` from `any` to `This firewall` port `51820`.
   * **WireGuard (Group) Interface:** `Pass` `any` from `WireGuard (Group) net` (`10.8.0.0/24`) to `any` (required for full-tunnel internet + internal VLAN access).
4. **Hybrid Outbound NAT:** Switched OPNsense Outbound NAT to **Hybrid** and added a manual rule on `WAN` translating `WireGuard (Group) net` to `Interface address`.
5. **Unbound Split-DNS &amp; Wake-on-LAN:** Routed VPN client DNS to OPNsense Unbound for internal HTTPS hostname resolution, and enabled WoL on the Arch Linux NIC so OPNsense can power it on remotely.

### Sanitized Client Configuration (`client.conf`)

```ini
[Interface]
PrivateKey = <CLIENT_PRIVATE_KEY>
Address = 10.8.0.2/32
DNS = 10.8.0.1
MTU = 1360

[Peer]
PublicKey = <SERVER_PUBLIC_KEY>
Endpoint = <ISP_PUBLIC_IP>:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
```

---

## 🐛 Troubleshooting & Pitfalls

| Issue | Root Cause | Resolution |
| :--- | :--- | :--- |
| Handshake succeeds but no internet/VLAN egress | Missing NAT translation for `10.8.0.0/24` on `WAN` | Enabled **Hybrid Outbound NAT** and added `WireGuard (Group) net` → `WAN Interface address` |
| Packet fragmentation / stalled HTTPS over cellular | Default MTU (`1420`) too high over Double NAT / PPPoE | Lowered client `MTU = 1360` and set `PersistentKeepalive = 25` |

---

## 📌 Key Takeaways

* **Zero Public Exposure:** Proxmox and OPNsense remain completely invisible from the WAN while remaining reachable from anywhere.
* **Energy &amp; Security Efficiency:** Combining WireGuard with Wake-on-LAN avoids leaving power-hungry workstations running 24/7.

---
[← Back to Homelab Experiments](../README.md)
