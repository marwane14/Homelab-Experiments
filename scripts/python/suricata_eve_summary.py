#!/usr/bin/env python3
"""Summarize Suricata IDS alerts from eve.json (zero external dependencies)."""

from __future__ import annotations

import argparse
import json
import sys
from collections import Counter
from pathlib import Path

DEMO_EVENTS = [
    {"event_type": "alert", "src_ip": "192.168.20.45", "dest_port": 22, "alert": {"signature": "ET SCAN Potential SSH Scan", "severity": 2}},
    {"event_type": "alert", "src_ip": "192.168.20.45", "dest_port": 22, "alert": {"signature": "ET SCAN Potential SSH Scan", "severity": 2}},
    {"event_type": "alert", "src_ip": "203.0.113.10", "dest_port": 443, "alert": {"signature": "ET EXPLOIT Possible TLS Heartbleed", "severity": 1}},
    {"event_type": "alert", "src_ip": "198.51.100.77", "dest_port": 80, "alert": {"signature": "ET POLICY Suspicious User-Agent", "severity": 3}},
    {"event_type": "dns", "src_ip": "192.168.10.16", "dest_port": 53},
]

SEVERITY_LABELS = {1: "High (1)", 2: "Medium (2)", 3: "Low (3)"}


def parse_events(lines, min_severity: int) -> dict:
    total_lines = 0
    total_alerts = 0
    severities: Counter[int] = Counter()
    signatures: Counter[str] = Counter()
    src_ips: Counter[str] = Counter()
    dest_ports: Counter[int] = Counter()

    for raw in lines:
        raw = raw.strip()
        if not raw:
            continue
        total_lines += 1
        try:
            event = json.loads(raw)
        except json.JSONDecodeError:
            continue

        if event.get("event_type") != "alert":
            continue

        alert = event.get("alert", {})
        sev = int(alert.get("severity", 3))
        if sev > min_severity:
            continue

        total_alerts += 1
        severities[sev] += 1
        signatures[alert.get("signature", "Unknown")] += 1
        if "src_ip" in event:
            src_ips[str(event["src_ip"])] += 1
        if "dest_port" in event:
            dest_ports[int(event["dest_port"])] += 1

    return {
        "total_lines": total_lines,
        "total_alerts": total_alerts,
        "severities": severities,
        "signatures": signatures,
        "src_ips": src_ips,
        "dest_ports": dest_ports,
    }


def print_report(stats: dict, top_n: int) -> None:
    print("=== Suricata eve.json Alert Summary ===")
    print(f"Lines parsed : {stats['total_lines']}")
    print(f"Alerts matched: {stats['total_alerts']}\n")

    print("Severity breakdown:")
    for sev in (1, 2, 3):
        if stats["severities"][sev]:
            print(f"  - {SEVERITY_LABELS[sev]}: {stats['severities'][sev]}")

    print(f"\nTop {top_n} Signatures:")
    for sig, count in stats["signatures"].most_common(top_n):
        print(f"  {count:>4}x  {sig}")

    print(f"\nTop {top_n} Source IPs:")
    for ip, count in stats["src_ips"].most_common(top_n):
        print(f"  {count:>4}x  {ip}")

    print(f"\nTop {top_n} Destination Ports:")
    for port, count in stats["dest_ports"].most_common(top_n):
        print(f"  {count:>4}x  {port}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Summarize Suricata eve.json alerts.")
    parser.add_argument("eve_file", nargs="?", type=Path, help="Path to Suricata eve.json")
    parser.add_argument("--top", type=int, default=10, help="Number of top entries to show (default: 10)")
    parser.add_argument("--min-severity", type=int, choices=[1, 2, 3], default=3, help="Include alerts up to severity N (1=High, 3=Low)")
    parser.add_argument("--json", action="store_true", dest="as_json", help="Output summary as JSON")
    parser.add_argument("--demo", action="store_true", help="Run with built-in sample events")
    args = parser.parse_args()

    if args.demo:
        lines = [json.dumps(e) for e in DEMO_EVENTS]
    elif args.eve_file:
        if not args.eve_file.is_file():
            print(f"Error: file not found: {args.eve_file}", file=sys.stderr)
            return 1
        lines = args.eve_file.open("r", encoding="utf-8", errors="replace")
    else:
        parser.print_help()
        return 1

    try:
        stats = parse_events(lines, args.min_severity)
    finally:
        if hasattr(lines, "close"):
            lines.close()

    if args.as_json:
        payload = {
            "total_lines": stats["total_lines"],
            "total_alerts": stats["total_alerts"],
            "severities": dict(stats["severities"]),
            "top_signatures": stats["signatures"].most_common(args.top),
            "top_src_ips": stats["src_ips"].most_common(args.top),
            "top_dest_ports": stats["dest_ports"].most_common(args.top),
        }
        print(json.dumps(payload, indent=2))
    else:
        print_report(stats, args.top)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
