# 🛡️ Lab 06 — Wazuh SIEM Integration with OPNsense & Suricata

![Category](https://img.shields.io/badge/Category-SIEM_%26_Threat_Detection-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square)
![Version](https://img.shields.io/badge/Wazuh-v4.14.9-005571?style=flat-square)
![Date](https://img.shields.io/badge/Date-2026--12--06-lightgrey?style=flat-square)

> [!NOTE]
> **TL;DR & Skills Demonstrated**
> - Deployed a containerized **Wazuh SIEM** single-node stack (`Manager`, `OpenSearch Indexer`, `Dashboard`) via Docker Compose on an Ubuntu VM.
> - Integrated **OPNsense + Suricata IDS** using **Wazuh Agent `v4.14.9`**, **Syslog (`UDP/514`)**, and **`eve.json`** log collection.
> - Resolved **5 production-grade issues** layer by layer: OpenSearch disk watermarks, internal PKI/TLS chain mismatch, agent version mismatch, broken symlinks, and `tcpdump` packet-level ingestion debugging.

---

## 🕸️ SIEM Architecture & Telemetry Flow

```mermaid
flowchart LR
    subgraph Edge["🔥 Perimeter — Protectli OPNsense"]
        FW["OPNsense Firewall"]
        SUR["Suricata IDS<br/>(eve.json)"]
        AGT["Wazuh Agent v4.14.9"]
    end

    subgraph SIEM["🐳 Ubuntu Docker VM — Wazuh SIEM Stack"]
        MGR["Wazuh Manager<br/>(wazuh-logcollector · UDP/514)"]
        IDX["OpenSearch Indexer<br/>(Disk Watermarks &amp; Storage)"]
        DSH["Wazuh Dashboard<br/>(HTTPS WebUI)"]
    end

    FW -->|"Syslog UDP/514"| MGR
    SUR -->|"eve.json"| AGT
    AGT -->|"Encrypted Agent Channel"| MGR
    MGR -->|"Verified TLS"| IDX
    IDX -->|"Verified TLS (wazuh.indexer)"| DSH
```

---

## 🔍 Layer-by-Layer Debugging Methodology

```mermaid
flowchart LR
    L1["1️⃣ Infrastructure<br/>Disk &amp; OpenSearch Watermarks"] --> L2["2️⃣ Transport Security<br/>Internal PKI / TLS Chain"]
    L2 --> L3["3️⃣ Agent Health<br/>Version Alignment → Active"]
    L3 --> L4["4️⃣ Network Layer<br/>tcpdump UDP/514"]
    L4 --> L5["5️⃣ App Ingestion<br/>wazuh-logcollector &amp; eve.json"]
```

---

## 🛠️ Environment

| Component | Details |
| :--- | :--- |
| **SIEM Host** | Ubuntu VM (`VLAN_SERVEURS`) running Docker &amp; Docker Compose |
| **SIEM Stack** | Wazuh Single-Node `v4.14.9` (Manager, OpenSearch Indexer, Dashboard) |
| **Perimeter Sensor** | Protectli Vault — OPNsense + Suricata IDS |
| **Agent &amp; Protocols** | Wazuh Agent `v4.14.9`, Syslog (`UDP/514`), Suricata `eve.json` |

---

## 🐛 Troubleshooting Matrix (5 Resolved Issues)

| # | Layer | Issue | Root Cause | Resolution |
| :---: | :--- | :--- | :--- | :--- |
| **1** | **Storage** | OpenSearch Indexer blocked indexing during `v4.14.9` migration | Disk usage crossed OpenSearch **disk watermarks** | Pruned unused Docker images/volumes to free disk space and cleanly recreated containers |
| **2** | **PKI / TLS** | Dashboard failed to connect: `unable to verify the first certificate` | Certificate hostname/CA mismatch (`demo.indexer` vs `wazuh.indexer`) | Realigned generated certificates and validated the full TLS trust chain instead of disabling SSL verification |
| **3** | **Agent** | OPNsense agent failed to register / report | Version mismatch between OPNsense agent and Docker Manager | Aligned both sides on **`v4.14.9`**; agent transitioned to `Active` |
| **4** | **Collection** | Log collection errors on agent | Broken symlink on `active-responses.log` &amp; unverified `eve.json` read access | Fixed the `active-responses.log` symlink and confirmed `wazuh-logcollector` reads Suricata `eve.json` without permission errors |
| **5** | **Network** | Suricata alerts not appearing in Dashboard despite Syslog `UDP/514` | Needed to isolate network delivery vs Manager parsing/ingestion | Ran `tcpdump -i any udp port 514` on Manager to confirm packet arrival, isolating the issue to ingestion/parsing config |

---

## 📌 Key Takeaways

* **Containerized SIEM Operations:** Running Wazuh + OpenSearch in Docker requires active lifecycle and disk-space management (image pruning + volume monitoring) to avoid hitting OpenSearch watermarks.
* **Never Bypass TLS:** Fixing PKI mismatches (`demo.indexer` → `wazuh.indexer`) builds real-world troubleshooting muscle instead of masking issues with `ssl_verify: false`.
* **Systematic Triage:** Moving bottom-up from **Disk → TLS → Agent → `tcpdump` → `logcollector`** isolates root causes in minutes.

---
[← Back to Homelab Experiments](../README.md)
