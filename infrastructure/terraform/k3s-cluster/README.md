# 🏗️ Terraform — Proxmox K3s Cluster (3 Debian 12 Nodes)

![Provider](https://img.shields.io/badge/Provider-bpg%2Fproxmox_%7E%3E_0.66-7B42BC?style=flat-square)
![Security](https://img.shields.io/badge/TLS-Strict_Verification-brightgreen?style=flat-square)

> [!NOTE]
> **Status: Upcoming Blueprint** — Drafted for my next lab phase (not yet deployed on Proxmox).

Declarative provisioning of a lightweight **3-node K3s cluster** (`1 Master + 2 Workers`) on `VLAN_SERVEURS` (`192.168.10.0/24`), sized to fit comfortably alongside the Wazuh SIEM VM on a **16 GB RAM** Proxmox Mini PC.

---

## 💾 16 GB RAM Host Budget

| VM / Service | IP | vCPU | RAM | Disk |
| :--- | :--- | :---: | :---: | :---: |
| `k3s-master-01` (VMID `301`) | `192.168.10.31` | 2 | 2 GB | 20 GB |
| `k3s-worker-01` (VMID `302`) | `192.168.10.32` | 2 | 2 GB | 20 GB |
| `k3s-worker-02` (VMID `303`) | `192.168.10.33` | 2 | 2 GB | 20 GB |
| **Total K3s Cluster** | — | **6** | **6 GB** | **60 GB** |

*(Leaves ~10 GB RAM for Proxmox VE, Wazuh SIEM VM `192.168.10.16`, and other containers.)*

---

## 🚀 Quickstart

### 1. Create the Debian 12 Cloud-Init Template (`VMID 9000`) on Proxmox

```bash
wget https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-genericcloud-amd64.qcow2
qm create 9000 --name debian-12-cloudinit --memory 1024 --net0 virtio,bridge=vmbr0
qm importdisk 9000 debian-12-genericcloud-amd64.qcow2 local-lvm
qm set 9000 --scsihw virtio-scsi-pci --scsi0 local-lvm:vm-9000-disk-0
qm set 9000 --ide2 local-lvm:cloudinit --boot c --bootdisk scsi0
qm set 9000 --serial0 socket --vga serial0 --agent enabled=1
qm template 9000
```

### 2. Provision the Cluster

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your ssh_public_key
export TF_VAR_proxmox_api_token="terraform@pve!iac=<your-token-secret>"

terraform init
terraform plan
terraform apply
```

> [!TIP]
> Once `terraform apply` finishes, run the [Ansible Playbook](../../ansible/README.md) to harden the OS, install K3s, and enroll all 3 nodes into Wazuh SIEM.

---
[← Back to Infrastructure](../../README.md)
