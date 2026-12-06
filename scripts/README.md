# ⌨️ Automation & Utility Scripts

![Status](https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square)

Zero-dependency Bash and Python utilities built for daily homelab healthchecks, Docker/Wazuh maintenance, and Suricata log triage.

| Script | Language | Purpose | Quick Run |
| :--- | :---: | :--- | :--- |
| [`homelab-healthcheck.sh`](./bash/homelab-healthcheck.sh) | Bash | Check OPNsense, Proxmox, Wazuh TCP ports &amp; TLS expiry | `./scripts/bash/homelab-healthcheck.sh` |
| [`docker-wazuh-maintenance.sh`](./bash/docker-wazuh-maintenance.sh) | Bash | Prevent OpenSearch disk watermarks &amp; safely prune Docker | `./scripts/bash/docker-wazuh-maintenance.sh status` |
| [`suricata_eve_summary.py`](./python/suricata_eve_summary.py) | Python | Summarize Suricata `eve.json` alerts (top signatures, IPs, ports) | `python3 scripts/python/suricata_eve_summary.py --demo` |

> [!WARNING]
> Audit any script interacting with network interfaces or Docker stacks in an isolated test environment before running it in production.

---
[← Back to Repository Root](../README.md)
