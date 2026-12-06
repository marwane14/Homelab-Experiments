#!/usr/bin/env bash
# Docker & Wazuh/OpenSearch Maintenance — prevents disk-watermark lockouts without touching volumes.
set -euo pipefail

WATERMARK_WARN_PCT="${WATERMARK_WARN_PCT:-80}"
STACK_DIR="${2:-${STACK_DIR:-.}}"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

usage() {
  cat <<EOF
Usage: $(basename "$0") <status|cleanup|restart> [stack_dir]

Commands:
  status              Show disk usage vs OpenSearch watermark (${WATERMARK_WARN_PCT}%), docker df, and containers (default)
  cleanup             Prune unused Docker images & build cache (NEVER deletes volumes)
  restart [dir]       Run 'docker compose down && docker compose up -d' in stack_dir

Environment overrides:
  WATERMARK_WARN_PCT  (default: 80 — warns before OpenSearch 85% low watermark)
  STACK_DIR           (default: current directory)
EOF
}

require_docker() {
  if ! command -v docker >/dev/null 2>&1; then
    echo -e "${RED}Error: docker is not installed or not in PATH.${NC}" >&2
    exit 1
  fi
}

cmd_status() {
  local used_pct
  used_pct=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')

  echo "=== Disk & OpenSearch Watermark Check ==="
  if (( used_pct >= WATERMARK_WARN_PCT )); then
    printf "${RED}[WARN]${NC} Root disk usage is %s%% (threshold: %s%% — OpenSearch low watermark is 85%%)\n" "$used_pct" "$WATERMARK_WARN_PCT"
  else
    printf "${GREEN}[OK]${NC}   Root disk usage is %s%% (threshold: %s%%)\n" "$used_pct" "$WATERMARK_WARN_PCT"
  fi

  require_docker
  echo ""
  echo "=== Docker Disk Usage ==="
  docker system df
  echo ""
  echo "=== Containers ==="
  docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

cmd_cleanup() {
  require_docker
  echo -e "${YELLOW}Pruning unused Docker images and build cache (volumes are preserved)...${NC}"
  docker image prune -af
  docker builder prune -af
  echo ""
  cmd_status
}

cmd_restart() {
  require_docker
  if [[ ! -f "${STACK_DIR}/docker-compose.yml" && ! -f "${STACK_DIR}/compose.yml" ]]; then
    echo -e "${RED}Error: no compose file found in '${STACK_DIR}'.${NC}" >&2
    exit 1
  fi
  echo "Restarting Docker Compose stack in ${STACK_DIR}..."
  (cd "$STACK_DIR" && docker compose down && docker compose up -d)
}

case "${1:-status}" in
  -h|--help) usage ;;
  status)    cmd_status ;;
  cleanup)   cmd_cleanup ;;
  restart)   cmd_restart ;;
  *)
    echo -e "${RED}Unknown command: ${1}${NC}" >&2
    usage
    exit 1
    ;;
esac
