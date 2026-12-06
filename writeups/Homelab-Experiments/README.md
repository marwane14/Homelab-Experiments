# 🧪 Homelab Experiments

Empirical security engineering, infrastructure hardening, and SIEM/IDS integration labs.

| # | Lab | Status | Date | Focus |
| :---: | :--- | :---: | :---: | :--- |
| **01** | [OPNsense VLAN Segmentation &amp; DHCP Migration](./01-OPNsense-VLAN-Segmentation-DHCP-Migration/README.md) | ![Done](https://img.shields.io/badge/Completed-brightgreen?style=flat-square) | 2026-05-24 | 802.1Q VLANs, Default Deny, KEA → ISC DHCPv4 |
| **02** | [Secure Linux Remote Desktop via Tailscale](./02-Secure-Remote-Desktop-Tailscale/README.md) | ![Done](https://img.shields.io/badge/Completed-brightgreen?style=flat-square) | 2026-06-07 | Wayland RDP, Zero-Trust overlay, `T1133` |
| **03** | [WireGuard Full-Tunnel VPN &amp; Wake-on-LAN](./03-WireGuard-Full-Tunnel-WoL/README.md) | ![Done](https://img.shields.io/badge/Completed-brightgreen?style=flat-square) | 2026-07-09 | Double NAT, Hybrid Outbound NAT, Unbound Split-DNS, WoL |
| **04** | [Proxmox VE Automated TLS via Cloudflare](./04-Proxmox-ACME-TLS-Cloudflare/README.md) | ![Done](https://img.shields.io/badge/Completed-brightgreen?style=flat-square) | 2026 | Let's Encrypt DNS-01, scoped Cloudflare token, `pveproxy` |
| **05** | [Proxmox LXC Automation with Terraform](./05-Terraform-Proxmox-LXC/README.md) | ![WIP](https://img.shields.io/badge/Phase_1_Done-yellow?style=flat-square) | 2026-11-08 | `telmate/proxmox`, strict TLS, unprivileged LXC |
| **06** | [Wazuh SIEM + OPNsense &amp; Suricata](./06-Wazuh-SIEM-OPNsense-Suricata/README.md) | ![Done](https://img.shields.io/badge/Completed-brightgreen?style=flat-square) | 2026-12-06 | Wazuh `v4.14.9` Docker, OpenSearch, PKI/TLS, `tcpdump` |
| **07** | [DevSecOps CI/CD Pipeline &amp; K3s IaC Blueprints](./07-DevSecOps-CI-CD-Trivy-Checkov-IaC-Blueprints/README.md) | ![CI Active](https://img.shields.io/badge/CI_Active_%C2%B7_Blueprint-blue?style=flat-square) | 2026-12-06 | GitHub Actions (Trivy, Checkov) + K3s Terraform/Ansible blueprints |

---
[← Back to Writeups](../README.md)
