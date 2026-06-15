#!/bin/bash
# Docker Development Stack - One-time Setup
# Usage: ./scripts/setup.sh
# Alternative to `make setup` for environments without Make

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SCRIPT_DIR"

echo "=== Docker Development Stack Setup ==="
echo ""

# 1. Create shared Docker network if not exists
NETWORK_NAME="${NETWORK_NAME:-local-dev-network}"
if docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
    echo "Network '$NETWORK_NAME' already exists"
else
    docker network create "$NETWORK_NAME"
    echo "Network '$NETWORK_NAME' created"
fi

# 2. Check prerequisites
if [ -f "scripts/check-prerequisites.sh" ]; then
    echo ""
    bash scripts/check-prerequisites.sh
fi

echo ""
echo "Setup complete. Run:"
echo "  docker compose up <service> -d"
echo "  make up-<service>"
echo ""
echo "Available services: postgres, pgadmin4, redis, redis-insight,"
echo "  zookeeper, kafka, kafka-ui, portainer, grafana, influxdb, waha, postgres-exporter"
echo ""
echo "IMPORTANT: Edit docker-compose.yml files and change all CHANGE_ME_* values before running services"
