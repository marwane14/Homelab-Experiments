# Project: Proxmox LXC Infrastructure Automation with Terraform (Part 1: Pre-Deployment & Auth Setup)
**Date:** November 8, 2026 | **Category:** Infrastructure as Code & Security | **MITRE Tactic:** Resource Development (TA0042) / T1078

## 1. Objective
Document Phase 1 of the Proxmox LXC container automation project using Terraform. This phase covers host environment preparation, provider authentication setup, declarative code structure, and initial validation prior to actual infrastructure deployment (`terraform apply`).

## 🛠2. Environment & Tools
* **Host Machine:** `docker-dashboard` VM (Debian/Ubuntu OS)
* **IaC Engine:** Terraform (installed via official HashiCorp GPG keyring: `hashicorp-archive-keyring.gpg`)
* **Working Directory:** `~/terraform-proxmox`
* **Target Hypervisor Endpoint:** `https://pve.marwane-eljaafari.fr:8006/api2/json`
* **Terraform Provider:** `telmate/proxmox` (version `3.0.1-rc6`)
* **TLS Security Profile:** Enforced TLS verification with valid Let's Encrypt certificate (`insecure = false` / explicit omission of `pm_tls_insecure = true` to mitigate MITM attacks).

## 3. Methodology & Execution
1. **Repository & Tooling Setup:**
   * Configured official HashiCorp apt repository and GPG key keyring (`hashicorp-archive-keyring.gpg`) to resolve package installation issues.
   * Initialized standard workspace structure under `~/terraform-proxmox`.

2. **Declarative Architecture (`main.tf`):**
   * Configured `telmate/proxmox` provider targeting the production PVE REST API endpoint.
   * Defined container resource `proxmox_lxc.ubuntu_container`:
     * **VMID & Hostname:** `250` / `ct-ubuntu-250`
     * **OS Image:** Ubuntu 22.04 standard template (`local:vztmpl/ubuntu-22.04-standard_22.04-1_amd64.tar.zst`)
     * **Container Isolation:** Unprivileged mode (`unprivileged = true`) for security hardening
     * **Disk Allocation:** 8 GB volume provisioned on the `local-lld` storage pool
     * **Networking:** Interface `eth0` bridged to `vmbr0` with dynamic IPv4 (DHCP) assignment

3. **Validation & Pre-Deployment Workflow:**
   * Executed `terraform init`: Successfully initialized workspace and downloaded provider plugin (`telmate/proxmox v3.0.1-rc6`) into `.terraform.lock.hcl`.

## 4. Results & Artifacts
* **Pre-Deployment Status:** Phase 1 complete. Lockfile successfully generated and provider dependencies cached.
* **Execution Blocker (Pending Live Deployment):** `terraform plan` returned HTTP 401 (`Authentication failed`).
  * **Root Cause Analysis:** `pm_api_token_id` and `pm_api_token_secret` attributes in `main.tf` contain placeholder/dummy values. Live resource instantiation (`terraform apply`) is on hold pending API authentication.

## 5. Lessons Learned & Troubleshooting
* **Scope Definition:** Phase 1 establishes the declarative base and security baseline. Actual container provisioning (Phase 2) is blocked until credential resolution.
* **Credential Hygiene:** API secrets must never be hardcoded in `main.tf`. Credentials should be injected via environment variables (`PM_API_TOKEN_ID`, `PM_API_TOKEN_SECRET`) or encrypted `.tfvars` files ignored by version control.
* **Next Steps for Phase 2 Live Deployment:**
  1. Generate scoped PVE API token following Least Privilege access principles.
  2. Export API tokens into local environment variables or `terraform.tfvars`.
  3. Execute `terraform plan` followed by `terraform apply` to achieve state deployment.
