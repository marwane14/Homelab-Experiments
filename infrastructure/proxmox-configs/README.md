# ⚙️ Proxmox VE Configuration Notes

Bare-metal hypervisor configuration hosting the lab's VMs and LXC containers.

| Parameter | Value |
| :--- | :--- |
| **Version** | Proxmox VE 8.x |
| **Management Endpoint** | `https://pve.homelab.example.com:8006` (`192.168.10.10` on `VLAN_SERVEURS`) |
| **Network Bridge** | `vmbr0` (VLAN-aware trunk to OPNsense) |
| **Storage Pool** | `local-lvm` / `local` |
| **TLS Certificate** | Let's Encrypt DNS-01 via Cloudflare ([Lab 04](../../writeups/Homelab-Experiments/04-Proxmox-ACME-TLS-Cloudflare/README.md)) |
| **IaC Provisioning** | Terraform `telmate/proxmox` ([Lab 05](../../writeups/Homelab-Experiments/05-Terraform-Proxmox-LXC/README.md)) |

---
[← Back to Infrastructure](../README.md)
