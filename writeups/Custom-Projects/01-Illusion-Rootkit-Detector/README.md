# 🔍 Project 01 — Illusion: Linux Rootkit & Anomaly Detector (V1)

![Category](https://img.shields.io/badge/Category-Custom_Security_Tooling-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-In_Progress_(V1)-yellow?style=flat-square)
![Stack](https://img.shields.io/badge/Stack-Rust_%C2%B7_eBPF_(Aya)_%C2%B7_Wazuh-orange?style=flat-square)
![MITRE](https://img.shields.io/badge/MITRE_ATT%26CK-T1014_Rootkit-red?style=flat-square)
![Repo](https://img.shields.io/badge/Repo-Private_(Student_Project)-lightgrey?style=flat-square)

> [!NOTE]
> **Overview**
> **Illusion** is a 3-member student Linux rootkit and system anomaly detector written in **Rust** (`https://github.com/marwane14/illusion-rootkit-detector`, private repository).
> - **V1** uses **eBPF + Aya** (verified by the Linux kernel verifier for safe kernel telemetry without risking a *kernel panic*) combined with userspace **cross-view** comparison against `/proc`, anomaly scoring, and **NDJSON alerting to Wazuh SIEM**.
> - **V2** (planned after V1) will explore a classic Loadable Kernel Module (**LKM**) approach inside the isolated lab.

---

## 🕸️ Dev / Test / Detection Pipeline

```mermaid
flowchart LR
    subgraph DEV["Dev"]
        direction TB
        C["Rust Workspace<br/>(Members A, B, C)"] --> R["GitHub Repo<br/>(PR-only main)"]
        R --> CI["GitHub Actions CI"]
    end

    subgraph TEST["TEST — Isolated Homelab Bench"]
        direction TB
        LAB["OPNsense VLAN_LAB (192.168.30.0/24)<br/>Proxmox KVM VM 104: illusion-lab<br/>(Ubuntu 24.04 · Kernel 6.8 + BTF · clean-state)"]
    end

    subgraph RES["Telemetry & SIEM"]
        direction TB
        LOG["/var/log/illusion/alerts.json<br/>(NDJSON)"]
        WAZUH["Wazuh SIEM (192.168.10.16)<br/>Rules 100100 (lvl 5) / 100101 (lvl 10)"]
    end

    CI --> LAB
    LAB --> LOG
    LOG -->|"Wazuh Agent TCP/1514"| WAZUH
```

---

## 👥 Team Architecture

| Member | Scope | V1 Objectives |
| :--- | :--- | :--- |
| **Member A** | Kernel space (`illusion-ebpf` / Aya) | Tracepoints `execve`, `openat`, `connect`, `init_module`; event streaming via `RingBuf` / `PerfEventArray` |
| **Member B** | Userspace (`crossview/`) | Cross-view comparison against `/proc`, `/proc/modules`, `/proc/net/tcp`, and `/proc/net/udp` |
| **Member C** | Scoring, reporting, CI/CD & Lab | Anomaly scoring rules, JSON/Markdown exports, GitHub Actions pipeline, isolated Proxmox `VLAN_LAB` + Wazuh SIEM integration |

---

## 🧰 Technical Components Implemented So Far

### 1. Rust Workspace (Edition 2024 + Aya `0.14.0`)

| Crate / Path | Role | Current State |
| :--- | :--- | :--- |
| `illusion-ebpf/` | `#![no_std]` eBPF kernel crate (`aya-ebpf`, `aya-log-ebpf`) | Attaches tracepoint `syscalls/sys_enter_execve` and emits eBPF logs |
| `illusion-common/` | Shared `#![no_std]` types between kernel and userspace | Workspace scaffold ready |
| `illusion/` | Userspace loader (`aya`, `aya-log`, `tokio`, `env_logger`, `anyhow`) | Raises `RLIMIT_MEMLOCK`, loads & attaches eBPF probe, runs async log consumer; scaffolds `ebpf.rs`, `crossview/`, `scoring/`, `report/` |
| `deploy/wazuh/` | SIEM integration configs | `agent_localfile.xml` + `local_rules.xml` (`100100` & `100101`) |
| `docs/` | Architecture & lab specs | `alert-schema.md` (NDJSON contract) + `lab-setup.md` (KVM/VLAN isolation guide) |

### 2. Wazuh JSON Alerting Contract (`NDJSON`)

Every event written to `/var/log/illusion/alerts.json` is a compact single-line JSON object:

```json
{"timestamp":"2026-01-15T14:30:00Z","detector":"illusion","module":"cross-view-proc","severity":"high","message":"PID 4242 observed by eBPF but missing from /proc"}
```

| Wazuh Rule ID | Level | Trigger Condition | Generated Description |
| :---: | :---: | :--- | :--- |
| **`100100`** | `5` | `decoded_as: json` & `detector == "illusion"` | `Illusion Detector [$(module)]: $(message)` |
| **`100101`** | `10` | `if_sid: 100100` & `severity` ∈ `{high, critical}` | `Illusion ALERTE CRITIQUE [$(module)]: $(message)` |

---

## 📊 Roadmap & Progress

- [x] GitHub repository governance (`main` branch protection, PR template, `CONTRIBUTING.md`, baseline CI workflow)
- [x] Rust Edition 2024 workspace with **Aya `0.14.0`** and A/B/C module structure
- [x] Initial eBPF tracepoint (`syscalls/sys_enter_execve`) and async `tokio` loader
- [x] NDJSON alert schema contract & Wazuh custom rules (`100100` / `100101`) deployed to manager
- [x] Isolated **`VLAN_LAB`** KVM test bench (`192.168.30.10/24`, BTF-enabled kernel `6.8`, `clang`/`llvm`/`bpftool`, Wazuh agent `003` active, rule `100101` validated end-to-end, `clean-state` snapshot) — see **[Lab 07](../../Homelab-Experiments/07-VLAN-LAB-Rootkit-Sandbox-Wazuh/README.md)**
- [ ] Expand eBPF probes (`openat`, `connect`, `init_module`) with `RingBuf` / `PerfEventArray`
- [ ] Implement userspace cross-view checks (`/proc`, `/proc/modules`, `/proc/net/{tcp,udp}`)
- [ ] Implement anomaly scoring engine and JSON/Markdown report exporters
- [ ] Add Rust CI jobs (`cargo fmt`, `clippy`, `test`)
- [ ] Run controlled rootkit detection campaigns inside `VLAN_LAB` (with temporary Internet rules disabled)

---

**Homelab Integration:** [Lab 07 — Isolated `VLAN_LAB` Rootkit Sandbox & Wazuh Alerting](../../Homelab-Experiments/07-VLAN-LAB-Rootkit-Sandbox-Wazuh/README.md)

---
[← Back to Custom Projects](../README.md)
