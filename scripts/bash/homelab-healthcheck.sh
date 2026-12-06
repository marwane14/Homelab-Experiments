#!/usr/bin/env bash
# Generic Homelab Healthcheck — checks core services & optional TLS cert expiry.
set -euo pipefail

OPNSENSE_IP="${OPNSENSE_IP:-192.168.10.1}"
PROXMOX_IP="${PROXMOX_IP:-192.168.10.10}"
PROXMOX_PORT="${PROXMOX_PORT:-8006}"
WAZUH_IP="${WAZUH_IP:-192.168.10.16}"
TLS_HOST="${TLS_HOST:-}"
TLS_PORT="${TLS_PORT:-8006}"
TIMEOUT="${TIMEOUT:-2}"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

usage() {
  cat <<EOF
Usage: $(basename "$0") [-h|--help]

Check TCP reachability of core homelab services (OPNsense, Proxmox, Wazuh)
and optionally verify TLS certificate expiration.

Environment overrides:
  OPNSENSE_IP   (default: 192.168.10.1)
  PROXMOX_IP    (default: 192.168.10.10)
  PROXMOX_PORT  (default: 8006)
  WAZUH_IP      (default: 192.168.10.16)
  TLS_HOST      (optional, e.g. pve.homelab.example.com)
  TLS_PORT      (default: 8006)
  TIMEOUT       (default: 2 seconds)
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

failures=0

check_tcp() {
  local label="$1"
  local host="$2"
  local port="$3"

  if timeout "$TIMEOUT" bash -c "exec 3<>/dev/tcp/${host}/${port}" 2>/dev/null; then
    printf "${GREEN}[OK]${NC}   %-28s (%s:%s)\n" "$label" "$host" "$port"
  else
    printf "${RED}[FAIL]${NC} %-28s (%s:%s)\n" "$label" "$host" "$port"
    failures=$((failures + 1))
  fi
}

check_tls() {
  local host="$1"
  local port="$2"

  if ! command -v openssl >/dev/null 2>&1; then
    printf "${YELLOW}[WARN]${NC} openssl not found — skipping TLS check\n"
    return 0
  fi

  local end_date
  end_date=$(echo | timeout "$TIMEOUT" openssl s_client -servername "$host" -connect "${host}:${port}" 2>/dev/null \
    | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2 || true)

  if [[ -z "$end_date" ]]; then
    printf "${RED}[FAIL]${NC} %-28s (%s:%s)\n" "TLS Certificate" "$host" "$port"
    failures=$((failures + 1))
    return 0
  fi

  local end_epoch now_epoch days_left
  end_epoch=$(date -d "$end_date" +%s 2>/dev/null || echo 0)
  now_epoch=$(date +%s)
  days_left=$(( (end_epoch - now_epoch) / 86400 ))

  if (( days_left < 15 )); then
    printf "${YELLOW}[WARN]${NC} %-28s (%s — %d days left)\n" "TLS Certificate" "$host" "$days_left"
  else
    printf "${GREEN}[OK]${NC}   %-28s (%s — %d days left)\n" "TLS Certificate" "$host" "$days_left"
  fi
}

echo "=== Homelab Healthcheck ==="
check_tcp "OPNsense WebGUI" "$OPNSENSE_IP" 443
check_tcp "OPNsense Unbound DNS" "$OPNSENSE_IP" 53
check_tcp "Proxmox VE WebGUI" "$PROXMOX_IP" "$PROXMOX_PORT"
check_tcp "Wazuh Manager (Agent)" "$WAZUH_IP" 1514
check_tcp "Wazuh Dashboard" "$WAZUH_IP" 443

if [[ -n "$TLS_HOST" ]]; then
  check_tls "$TLS_HOST" "$TLS_PORT"
fi

echo "==========================="
if (( failures > 0 )); then
  echo -e "${RED}${failures} check(s) failed.${NC}"
  exit 1
fi
echo -e "${GREEN}All checks passed.${NC}"
