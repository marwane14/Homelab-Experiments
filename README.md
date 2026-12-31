<div align="center">

# 🛡️ Homelab & DevSecOps Security Lab

**Hands-on cybersecurity, network segmentation, SIEM detection, and Infrastructure-as-Code engineering on bare-metal hardware.**

![OPNsense](https://img.shields.io/badge/OPNsense-D94F00?style=for-the-badge&logo=opnsense&logoColor=white)
![Proxmox VE](https://img.shields.io/badge/Proxmox_VE-E57000?style=for-the-badge&logo=proxmox&logoColor=white)
![Wazuh SIEM](https://img.shields.io/badge/Wazuh_SIEM-005571?style=for-the-badge&logo=wazuh&logoColor=white)
![Suricata IDS](https://img.shields.io/badge/Suricata_IDS-E33B2B?style=for-the-badge&logo=suricata&logoColor=white)
![WireGuard](https://img.shields.io/badge/WireGuard-88171A?style=for-the-badge&logo=wireguard&logoColor=white)
![Tailscale](https://img.shields.io/badge/Tailscale-242424?style=for-the-badge&logo=tailscale&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Cloudflare](https://img.shields.io/badge/Cloudflare-F38020?style=for-the-badge&logo=cloudflare&logoColor=white)
![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)
![Rust](https://img.shields.io/badge/Rust-000000?style=for-the-badge&logo=rust&logoColor=white)
![eBPF](https://img.shields.io/badge/eBPF_(Aya)-F59E0B?style=for-the-badge&logo=linux&logoColor=white)

</div>

---

## 📸 Visual Lab Showcase

<table>
  <tr>
    <td width="45%" align="center">
      <img src="./assets/homelab-rack.jpg" alt="Physical Homelab Mini-Rack" width="100%"/>
      <br/>
      <sub><b>Physical Mini-Rack:</b> Protectli Vault (OPNsense), Proxmox Mini PC, Managed Switch &amp; NAS</sub>
    </td>
    <td width="55%" align="center">
      <img src="./assets/opnsense-dashboard-vlans.jpg" alt="OPNsense Segmented VLAN Dashboard" width="100%"/>
      <br/>
      <sub><b>OPNsense Live Telemetry:</b> Segmented VLANs (<code>VLAN_SERVEURS</code>, <code>VLAN_PERSONNEL</code>, <code>LAN</code>, <code>WAN</code>) &amp; firewall policy stats</sub>
    </td>
  </tr>
  <tr>
    <td width="45%" align="center">
      <img src="./assets/wazuh-discover-opnsense-logs.jpg" alt="Wazuh SIEM Live Ingestion" width="100%"/>
      <br/>
      <sub><b>Wazuh SIEM Live Ingestion:</b> OPNsense <code>filterlog</code> &amp; File Integrity Monitoring (<code>syscheck</code>) events</sub>
    </td>
    <td width="55%" align="center">
      <img src="./assets/opnsense-wazuh-agent-config.png" alt="OPNsense Wazuh Agent Configuration" width="100%"/>
      <br/>
      <sub><b>OPNsense ↔ Wazuh Agent (<code>TCP/1514</code>):</b> Suricata IDS event forwarding to SIEM</sub>
    </td>
  </tr>
</table>

---

## 🎯 What Is Live & Practiced Today

| Domain | Stack &amp; Tools | Practical Skills &amp; MITRE ATT&amp;CK Alignment | Lab |
| :--- | :--- | :--- | :--- |
| **Network Security &amp; Segmentation** | OPNsense, NETGEAR GS308Ev4, ISC DHCPv4 | Zero-Trust VLAN isolation, Default Deny policies, hybrid 802.1Q trunking (`TA0008` Lateral Movement mitigation) | [Lab 01](./writeups/Homelab-Experiments/01-OPNsense-VLAN-Segmentation-DHCP-Migration/README.md) · [Lab 07](./writeups/Homelab-Experiments/07-VLAN-LAB-Rootkit-Sandbox-Wazuh/README.md) |
| **SIEM &amp; Threat Detection** | Wazuh v4.14.9, OpenSearch, Docker, Suricata | Containerized SIEM ops, internal PKI/TLS chain debugging, `tcpdump` inspection, custom rules `100100`/`100101` | [Lab 06](./writeups/Homelab-Experiments/06-Wazuh-SIEM-OPNsense-Suricata/README.md) · [Lab 07](./writeups/Homelab-Experiments/07-VLAN-LAB-Rootkit-Sandbox-Wazuh/README.md) |
| **Rootkit Detection &amp; Isolated Lab** | Rust, eBPF (Aya), KVM (`VLAN_LAB`), Wazuh | Safe kernel telemetry, isolated sandbox snapshot/rollback, NDJSON alerting (`T1014` Rootkit) | [Lab 07](./writeups/Homelab-Experiments/07-VLAN-LAB-Rootkit-Sandbox-Wazuh/README.md) · [Project 01](./writeups/Custom-Projects/01-Illusion-Rootkit-Detector/README.md) |
| **PKI &amp; Automated TLS** | Let's Encrypt ACME, Cloudflare DNS-01, Unbound | Scoped RBAC API tokens, zero-WAN-exposure HTTPS, Split-Horizon DNS (`T1557` MITM mitigation) | [Lab 04](./writeups/Homelab-Experiments/04-Proxmox-ACME-TLS-Cloudflare/README.md) |
| **Zero-Trust Remote Access** | WireGuard, Tailscale, Wake-on-LAN, Wayland RDP | Double-NAT traversal, Hybrid Outbound NAT, overlay mesh vs port exposure (`T1133` / `T1572`) | [Lab 02](./writeups/Homelab-Experiments/02-Secure-Remote-Desktop-Tailscale/README.md) · [Lab 03](./writeups/Homelab-Experiments/03-WireGuard-Full-Tunnel-WoL/README.md) |
| **Infrastructure as Code** | Terraform, `telmate/proxmox`, LXC | Declarative unprivileged LXC provisioning, strict API TLS verification, secret hygiene (`TA0042` / `T1078`) | [Lab 05](./writeups/Homelab-Experiments/05-Terraform-Proxmox-LXC/README.md) |

---

## 🕸️ Architecture Overview

```mermaid
flowchart TB
    Remote["🌍 Remote Client<br/>WireGuard (10.8.0.2) / Tailscale"] -->|"UDP/51820 (Encrypted)"| ISP["📡 ISP Router<br/>Double NAT (192.168.1.1)"]
    ISP -->|"WAN (192.168.1.15)"| OPN["🔥 Protectli Vault — OPNsense<br/>Firewall · Suricata IDS · Unbound DNS · Wazuh Agent v4.14.9"]
    OPN -->|"802.1Q Trunk"| SW["🔀 NETGEAR GS308Ev4<br/>(802.1Q Managed Switch)"]

    SW -->|"VLAN 10 · 192.168.10.0/24"| SRV["🖥️ VLAN_SERVEURS<br/>Proxmox VE 9.3 (192.168.10.10) · NAS<br/>Wazuh SIEM (192.168.10.16) · Docker Dashboard"]
    SW -->|"VLAN 20 · 192.168.20.0/24"| PERS["💻 VLAN_PERSONNEL<br/>Arch Linux Workstation (192.168.20.10)<br/>Wayland RDP (Tailscale) · Wake-on-LAN"]
    SW -->|"VLAN 30 · 192.168.30.0/24"| LAB["🧪 VLAN_LAB (Isolated Sandbox)<br/>Ubuntu 24.04 KVM · illusion-lab (192.168.30.10)<br/>Rust / eBPF Rootkit Detector"]
    SW -->|"LAN · 192.168.196.0/24"| MGMT["🛡️ LAN Management<br/>Admin Access"]

    OPN -.->|"Syslog UDP/514 + Suricata eve.json"| SRV
    LAB -.->|"Wazuh Agent TCP/1514-1515"| SRV
    PERS -.->|"Admin SSH TCP/22"| LAB

    style OPN fill:#d94f00,color:#fff,stroke:#9a3700
    style SRV fill:#005571,color:#fff,stroke:#00384b
    style PERS fill:#1793d1,color:#fff,stroke:#0f628c
    style LAB fill:#6b21a8,color:#fff,stroke:#4c1d95
    style MGMT fill:#2d3748,color:#fff,stroke:#1a202c
    style Remote fill:#88171a,color:#fff,stroke:#5c0f11
```

---

## 🧪 Lab Writeups

| # | Experiment | Status | Key Stack | Summary |
| :---: | :--- | :---: | :--- | :--- |
| **01** | [OPNsense VLAN Segmentation &amp; DHCP Migration](./writeups/Homelab-Experiments/01-OPNsense-VLAN-Segmentation-DHCP-Migration/README.md) | ![Done](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square) | `OPNsense` `802.1Q` `ISC DHCPv4` | Isolated Proxmox &amp; personal traffic into strict VLANs; resolved KEA DHCPv4 lease failures. |
| **02** | [Secure Linux Remote Desktop via Tailscale](./writeups/Homelab-Experiments/02-Secure-Remote-Desktop-Tailscale/README.md) | ![Done](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square) | `Tailscale` `Wayland` `RDP` | Enabled remote Wayland desktop without exposing `3389/TCP` or breaking VLAN isolation. |
| **03** | [WireGuard Full-Tunnel VPN &amp; Wake-on-LAN](./writeups/Homelab-Experiments/03-WireGuard-Full-Tunnel-WoL/README.md) | ![Done](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square) | `WireGuard` `OPNsense` `Unbound` `WoL` | Full-tunnel VPN through Double NAT with Split-DNS and on-demand workstation wake-up. |
| **04** | [Proxmox VE Automated TLS via Cloudflare](./writeups/Homelab-Experiments/04-Proxmox-ACME-TLS-Cloudflare/README.md) | ![Done](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square) | `Proxmox VE` `ACME` `Cloudflare` | Automated Let's Encrypt DNS-01 TLS certificates for Proxmox with zero open WAN ports. |
| **05** | [Proxmox LXC Automation with Terraform](./writeups/Homelab-Experiments/05-Terraform-Proxmox-LXC/README.md) | ![WIP](https://img.shields.io/badge/Status-Phase_1_Done-yellow?style=flat-square) | `Terraform` `Proxmox API` `LXC` | Declarative unprivileged Ubuntu 22.04 LXC setup with strict TLS; Phase 2 awaiting API token. |
| **06** | [Wazuh SIEM + OPNsense &amp; Suricata Integration](./writeups/Homelab-Experiments/06-Wazuh-SIEM-OPNsense-Suricata/README.md) | ![Done](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square) | `Wazuh` `OpenSearch` `Suricata` `Docker` | Containerized SIEM ingesting OPNsense &amp; Suricata logs; full PKI, disk, and `tcpdump` debug. |
| **07** | [Isolated `VLAN_LAB` Rootkit Sandbox &amp; Wazuh Alerting](./writeups/Homelab-Experiments/07-VLAN-LAB-Rootkit-Sandbox-Wazuh/README.md) | ![Done](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square) | `OPNsense` `GS308Ev4` `Proxmox 9.3` `Wazuh` | Dedicated `VLAN 30` KVM sandbox with `vmbr0` `vlan-aware`, strict `RFC1918` isolation &amp; rule `100101` verified. |

---

## 🛠️ Custom Security Projects

| # | Project | Status | Stack | Summary |
| :---: | :--- | :---: | :--- | :--- |
| **01** | [Illusion — Linux Rootkit &amp; Anomaly Detector (V1)](./writeups/Custom-Projects/01-Illusion-Rootkit-Detector/README.md) | ![WIP](https://img.shields.io/badge/Status-In_Progress_(V1)-yellow?style=flat-square) | `Rust` `eBPF (Aya)` `Wazuh` `KVM` | 3-person student detector (`illusion-rootkit-detector`, private): Aya eBPF probe, cross-view plan &amp; live `VLAN_LAB` + Wazuh pipeline. |

---

## 🚀 DevSecOps & Cloud-Native Roadmap

> [!NOTE]
> Everything above is live in my homelab today. The roadmap below tracks my next learning phases — the Terraform K3s and Ansible blueprints under `infrastructure/` are drafted for upcoming deployment and not yet running on Proxmox.

| Phase | Stack | Status | Deliverables |
| :---: | :--- | :---: | :--- |
| **1** | **Terraform + Ansible + K3s** | ![Blueprint](https://img.shields.io/badge/Blueprint-Not_Deployed-lightgrey?style=flat-square) | [Terraform K3s Cluster](./infrastructure/terraform/k3s-cluster/README.md) · [Ansible Hardening &amp; K3s](./infrastructure/ansible/README.md) |
| **2** | **CI/CD Security Scanning (Trivy + Checkov)** | ![Planned](https://img.shields.io/badge/Status-Planned-lightgrey?style=flat-square) | Automated IaC &amp; secret scanning pipeline |
| **3** | **ArgoCD GitOps + App + NetworkPolicies** | ![Next](https://img.shields.io/badge/Status-Next-yellow?style=flat-square) | Helm/K8s manifests, TLS Ingress, pod-level Zero-Trust isolation |
| **4** | **K3s Telemetry → Wazuh + Python Anomaly Script** | ![Planned](https://img.shields.io/badge/Status-Planned-lightgrey?style=flat-square) | Automated log anomaly detection &amp; SIEM alerting |

---

## 📂 Repository Structure

| Directory | Purpose |
| :--- | :--- |
| [`./infrastructure/`](./infrastructure/README.md) | Hardware inventory, network topology, VLAN allocation, and Proxmox VE configuration notes |
| [`./writeups/`](./writeups/README.md) | Technical lab reports, custom security projects (`Illusion`), and CTF walkthroughs (planned) |
| [`./scripts/`](./scripts/README.md) | 3 ready-to-use Bash &amp; Python automation utilities (healthcheck, Docker/Wazuh maintenance, Suricata parser) |
| [`./assets/`](./assets/README.md) | Sanitized screenshots, rack photos, and architecture diagrams |
