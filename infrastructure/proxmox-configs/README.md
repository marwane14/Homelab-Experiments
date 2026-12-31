# ⚙️ Proxmox VE Configuration Notes

Bare-metal hypervisor configuration hosting the lab's VMs and LXC containers.

| Parameter | Value |
| :--- | :--- |
| **Version** | Proxmox VE 9.3 |
| **Management Endpoint** | `https://pve.homelab.example.com:8006` (`192.168.10.10` on `VLAN_SERVEURS`) |
| **Network Bridge** | `vmbr0` (`bridge-vlan-aware yes`, `bridge-vids 2-4094` — hybrid trunk to GS308Ev4 Port 2: VLAN `10` untagged, VLAN `30` tagged) |
| **Isolated Lab VM** | `VM 104` (`illusion-lab`, KVM, `cpu: host`, `tag=30`, `192.168.30.10/24`, baseline snapshot `clean-state`) — see [Lab 07](../../writeups/Homelab-Experiments/07-VLAN-LAB-Rootkit-Sandbox-Wazuh/README.md) |
| **Storage Pool** | `local-lvm` / `local` |
| **TLS Certificate** | Let's Encrypt DNS-01 via Cloudflare ([Lab 04](../../writeups/Homelab-Experiments/04-Proxmox-ACME-TLS-Cloudflare/README.md)) |
| **IaC Provisioning** | Terraform `telmate/proxmox` ([Lab 05](../../writeups/Homelab-Experiments/05-Terraform-Proxmox-LXC/README.md)) |

---
[← Back to Infrastructure](../README.md)
