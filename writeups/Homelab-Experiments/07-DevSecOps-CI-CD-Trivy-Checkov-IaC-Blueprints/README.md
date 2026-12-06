# 🔐 Lab 07 — DevSecOps CI/CD Pipeline & K3s IaC Blueprints

![Category](https://img.shields.io/badge/Category-DevSecOps_%26_CI%2FCD-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-CI_Active_%C2%B7_K3s_Blueprint-blue?style=flat-square)
![Tools](https://img.shields.io/badge/Tools-Trivy_%C2%B7_Checkov_%C2%B7_Terraform-7B42BC?style=flat-square)
![Date](https://img.shields.io/badge/Date-2026--12--06-lightgrey?style=flat-square)

> [!NOTE]
> **TL;DR & Transparent Status**
> - **Live & Active today:** Automated GitHub Actions security pipeline ([`devsecops-security.yml`](../../../.github/workflows/devsecops-security.yml)) running **Trivy** (`misconfig` + `secret`), **Checkov** (`terraform` + `ansible`), **Terraform `fmt`/`validate`**, and **Ansible `syntax-check`** on every push to `main`.
> - **Upcoming Blueprint (Not Deployed Yet):** Declarative 16 GB RAM-sized **Terraform Proxmox K3s** cluster ([`infrastructure/terraform/k3s-cluster/`](../../../infrastructure/terraform/k3s-cluster/README.md)) and **Ansible** hardening/K3s/Wazuh roles ([`infrastructure/ansible/`](../../../infrastructure/ansible/README.md)).

---

## 🕸️ Shift-Left CI/CD & Provisioning Flow

```mermaid
flowchart LR
    Push["📤 git push origin main"] --> CI{"🛡️ GitHub Actions Gate"}
    CI -->|"Active"| T1["🔍 Trivy<br/>Misconfig &amp; Secrets"]
    CI -->|"Active"| T2["✅ Checkov<br/>Terraform &amp; Ansible"]
    CI -->|"Active"| T3["🏗️ Terraform<br/>fmt &amp; validate"]
    CI -->|"Active"| T4["⚙️ Ansible<br/>syntax-check"]

    T1 & T2 & T3 & T4 -->|"Next Phase (Manual)"| PVE["🖥️ Proxmox VE<br/>3x Debian 12 K3s VMs → Wazuh"]
```

---

## 🛠️ Stack & Purpose

| Component | Status | Purpose |
| :--- | :---: | :--- |
| **GitHub Actions + Trivy + Checkov** | ![Active](https://img.shields.io/badge/Active-brightgreen?style=flat-square) | Automatically blocks leaked secrets, insecure Terraform/Ansible patterns, and syntax errors on every push |
| **Terraform (`bpg/proxmox`)** | ![Blueprint](https://img.shields.io/badge/Blueprint-lightgrey?style=flat-square) | Declaratively provisions 3 Debian 12 Cloud-Init VMs (`2 vCPU / 2 GB RAM` each = 6 GB total) on `VLAN_SERVEURS` |
| **Ansible (`hardening`, `k3s`, `wazuh_agent`)** | ![Blueprint](https://img.shields.io/badge/Blueprint-lightgrey?style=flat-square) | Hardens OS/SSH/UFW, deploys K3s (`1 Master + 2 Workers`), fetches `kubeconfig`, and enrolls nodes into Wazuh (`192.168.10.16`) |

---

## 🔒 Security Design Highlights

* **Least-Privilege CI/CD:** Workflow uses `permissions: contents: read` at the top level.
* **Strict TLS & Zero Hardcoded Secrets:** `bpg/proxmox` enforces `insecure = false`, and `proxmox_api_token` is injected via `TF_VAR_proxmox_api_token` (never committed).
* **Hardened Ansible Patterns:** Uses `ansible.builtin.get_url` with `validate_certs: true` instead of `curl | sh`, `no_log: true` on K3s join tokens, SSH key-only auth (`PermitRootLogin no`), and `UFW` Default Deny with explicit pod/service CIDRs (`10.42.0.0/16`, `10.43.0.0/16`).

---

## 🚀 Next Deployment Checklist (When Ready to Run)

1. Create the Debian 12 Cloud-Init template (`VMID 9000`) on Proxmox VE.
2. Export `TF_VAR_proxmox_api_token` and run `terraform init && terraform apply` in [`infrastructure/terraform/k3s-cluster/`](../../../infrastructure/terraform/k3s-cluster/README.md).
3. Run `ansible-playbook playbooks/site.yml` in [`infrastructure/ansible/`](../../../infrastructure/ansible/README.md).
4. Verify `kubectl get nodes -o wide` and confirm all 3 nodes appear `Active` in Wazuh.

---
[← Back to Homelab Experiments](../README.md)
