# 🔒 Lab 04 — Proxmox VE Automated TLS via Cloudflare DNS-01

![Category](https://img.shields.io/badge/Category-PKI_%26_TLS_Automation-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square)
![MITRE](https://img.shields.io/badge/MITRE_ATT%26CK-Mitigates_T1557_MITM-red?style=flat-square)
![Date](https://img.shields.io/badge/Date-2026-lightgrey?style=flat-square)

> [!NOTE]
> **TL;DR & Skills Demonstrated**
> - Automated **Let's Encrypt TLS** certificate issuance &amp; renewal for Proxmox VE (`pveproxy`) using **Cloudflare DNS-01** validation.
> - Eliminated inbound WAN port exposure (`80/443` remain sealed) and removed `insecure = true` from Terraform/API workflows.
> - Diagnosed registrar/nameserver delegation mismatches (`OVH` → `Cloudflare`) and enforced least-privilege API token scoping (`Zone.DNS:Edit`).

---

## 🕸️ DNS-01 Validation Flow

```mermaid
sequenceDiagram
    participant PVE as 🖥️ Proxmox VE (192.168.10.10)
    participant CF as ☁️ Cloudflare API (Zone.DNS:Edit)
    participant LE as 🔐 Let's Encrypt ACME

    PVE->>LE: Request TLS cert for pve.homelab.example.com
    LE-->>PVE: Return DNS-01 challenge token
    PVE->>CF: Create _acme-challenge TXT record (scoped token)
    LE->>CF: Query authoritative TXT record
    CF-->>LE: Validated (~15s)
    LE-->>PVE: Issue signed X.509 certificate
    PVE->>PVE: Bind cert to pveproxy (8006/TCP)
```

---

## 🛠️ Environment

| Component | Details |
| :--- | :--- |
| **Virtualization Host** | Proxmox VE 8.x (`192.168.10.10:8006`) |
| **Edge Resolver / Gateway** | OPNsense Unbound DNS (`192.168.10.1`) |
| **Domain Registrar** | OVH (NS delegated to Cloudflare: `<ns1>.ns.cloudflare.com`, `<ns2>.ns.cloudflare.com`) |
| **PKI / CA** | Let's Encrypt ACME (`cf-dns` plugin) |

---

## 🚀 Implementation Steps

1. **Delegation Diagnostics &amp; Sanitation:** Verified with `dig +trace` that `homelab.example.com` delegates authoritative DNS from OVH to Cloudflare (explaining why legacy OVH DNS plugin challenges timed out). Purged stale `_acme-challenge` TXT records.
2. **Least-Privilege Cloudflare Token:** Created a scoped API token with `Zone.DNS:Edit` restricted solely to `homelab.example.com`, and configured `CF_Token`, `CF_Account_ID`, and `CF_Zone_ID` in Proxmox ACME.
3. **Headless DNS-01 Issuance:** Triggered the ACME challenge from Proxmox VE (`TASK OK` in ~15s) and bound the signed certificate to `pveproxy`.
4. **Name Resolution:** Pointed Proxmox upstream DNS to OPNsense (`192.168.10.1`) and mapped `pve.homelab.example.com` → `192.168.10.10` across local VLANs and WireGuard peers.

---

## 🐛 Troubleshooting & Pitfalls

| Issue | Root Cause | Resolution |
| :--- | :--- | :--- |
| ACME DNS-01 timeouts with OVH plugin | Domain NS is delegated to Cloudflare, so OVH TXT records were orphaned | Switched Proxmox ACME plugin to `cf-dns` with a scoped Cloudflare token |
| Terraform / API clients requiring `pm_tls_insecure = true` | Self-signed Proxmox certificate untrusted by clients | Replaced with valid Let's Encrypt cert; strict TLS verification enforced |

---

## 📌 Key Takeaways

> [!TIP]
> **OPSEC — Split-DNS vs Public RFC 1918 Records**
> Publishing private RFC 1918 IPs (`192.168.10.10`) in public DNS zones leaks internal addressing to passive OSINT. In hardened setups, keep public zones clean and resolve internal hostnames exclusively via **OPNsense Unbound DNS overrides**.

* **Pre-Flight DNS Trace:** Always run `dig +trace NS domain.tld` before configuring ACME automation to confirm the active authoritative nameservers.

---
[← Back to Homelab Experiments](../README.md)
