# 🏗️ Lab 05 — Proxmox LXC Automation with Terraform (Phase 1)

![Category](https://img.shields.io/badge/Category-Infrastructure_as_Code-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-Phase_1_Done_%C2%B7_Phase_2_Pending-yellow?style=flat-square)
![MITRE](https://img.shields.io/badge/MITRE_ATT%26CK-TA0042_%2F_T1078-red?style=flat-square)
![Date](https://img.shields.io/badge/Date-2026--11--08-lightgrey?style=flat-square)

> [!NOTE]
> **TL;DR & Skills Demonstrated**
> - Bootstrapped a **Terraform** workspace (`telmate/proxmox v3.0.1-rc6`) targeting Proxmox VE with **strict TLS verification** (no `pm_tls_insecure`).
> - Defined an **unprivileged** Ubuntu 22.04 LXC container (`ct-ubuntu-250`) declaratively in `main.tf`.
> - Isolated Phase 2 live deployment (`terraform apply`) behind least-privilege **PVE API token** injection via environment variables.

---

## 🕸️ IaC Provisioning Pipeline

```mermaid
flowchart LR
    Code["📄 main.tf<br/>telmate/proxmox v3.0.1-rc6"] -->|"terraform init"| Lock["🔒 .terraform.lock.hcl<br/>(Phase 1 Complete)"]
    Lock -->|"terraform plan"| Auth{"🔑 PVE API Auth<br/>HTTP 401 Blocker"}
    Auth -->|"Export PM_API_TOKEN_*"| Apply["🚀 terraform apply<br/>ct-ubuntu-250 (Phase 2)"]
```

---

## 🛠️ Environment

| Component | Details |
| :--- | :--- |
| **Control Host** | `docker-dashboard` VM (Debian/Ubuntu) |
| **IaC Engine** | Terraform (HashiCorp official apt repo + GPG keyring) |
| **Target Endpoint** | `https://pve.homelab.example.com:8006/api2/json` |
| **Provider** | `telmate/proxmox` (`v3.0.1-rc6`) |
| **Target LXC** | `ct-ubuntu-250` (VMID `250`, `unprivileged = true`, 8 GB on `local-lvm`, `vmbr0` DHCP) |

---

## 🚀 Implementation Steps

1. **Tooling Setup:** Installed Terraform via the official HashiCorp GPG keyring (`hashicorp-archive-keyring.gpg`) and initialized `~/terraform-proxmox`.
2. **Declarative Configuration (`main.tf`):** Configured `telmate/proxmox` with strict TLS and defined `proxmox_lxc.ubuntu_container` (`unprivileged = true` for container isolation).
3. **Provider Initialization:** Ran `terraform init`, caching `telmate/proxmox v3.0.1-rc6` into `.terraform.lock.hcl`.

### Reference `main.tf` Structure (Sanitized)

```hcl
terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "3.0.1-rc6"
    }
  }
}

provider "proxmox" {
  pm_api_url = "https://pve.homelab.example.com:8006/api2/json"
  # Credentials injected via PM_API_TOKEN_ID / PM_API_TOKEN_SECRET env vars
}

resource "proxmox_lxc" "ubuntu_container" {
  target_node  = "pve"
  vmid         = 250
  hostname     = "ct-ubuntu-250"
  ostemplate   = "local:vztmpl/ubuntu-22.04-standard_22.04-1_amd64.tar.zst"
  unprivileged = true

  rootfs {
    storage = "local-lvm"
    size    = "8G"
  }

  network {
    name   = "eth0"
    bridge = "vmbr0"
    ip     = "dhcp"
  }
}
```

---

## 🐛 Troubleshooting & Pitfalls

| Issue | Root Cause | Resolution |
| :--- | :--- | :--- |
| `terraform plan` failed with `HTTP 401 (Authentication failed)` | Placeholder values used for `pm_api_token_id` and `pm_api_token_secret` | Phase 2 pending: generate scoped PVE API token and inject via `PM_API_TOKEN_ID` / `PM_API_TOKEN_SECRET` |

---

## 📌 Key Takeaways

* **Credential Hygiene:** Never hardcode API secrets in `main.tf`; always use environment variables or gitignored `.tfvars` files.
* **End-to-End TLS:** Leveraging Lab 04's Let's Encrypt certificate allows Terraform to communicate with Proxmox without disabling TLS verification.

---
[← Back to Homelab Experiments](../README.md)
