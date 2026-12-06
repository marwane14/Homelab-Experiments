# 🐚 Bash System Utilities

![Status](https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square)

## 1. [`homelab-healthcheck.sh`](./homelab-healthcheck.sh)
Checks TCP reachability for OPNsense (`443`, `53`), Proxmox VE (`8006`), and Wazuh (`1514`, `443`), plus optional TLS certificate expiration.

```bash
./scripts/bash/homelab-healthcheck.sh
TLS_HOST=pve.homelab.example.com ./scripts/bash/homelab-healthcheck.sh
```

## 2. [`docker-wazuh-maintenance.sh`](./docker-wazuh-maintenance.sh)
Monitors root disk usage against OpenSearch's `85%` low watermark and safely prunes unused Docker images/build cache **without touching volumes**.

```bash
./scripts/bash/docker-wazuh-maintenance.sh status
./scripts/bash/docker-wazuh-maintenance.sh cleanup
./scripts/bash/docker-wazuh-maintenance.sh restart /path/to/wazuh-docker
```

---
[← Back to Scripts](../README.md)
