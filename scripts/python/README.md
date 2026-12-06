# 🐍 Python Automation Utilities

![Status](https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square)

## [`suricata_eve_summary.py`](./suricata_eve_summary.py)
Zero-dependency Python 3 script that parses Suricata `eve.json` (NDJSON) and prints a severity breakdown, top signatures, top source IPs, and top destination ports.

```bash
# Test immediately with built-in sample events:
python3 scripts/python/suricata_eve_summary.py --demo

# Parse a real Suricata eve.json (High & Medium alerts only, JSON output):
python3 scripts/python/suricata_eve_summary.py /var/log/suricata/eve.json --min-severity 2 --json
```

---
[← Back to Scripts](../README.md)
