# Grafana

Grafana 11.1.0 visualization and monitoring platform.

## Quick Start

```bash
make up-grafana    # from root (recommended)
# or: docker compose up -d
```

## Connection Details

| Property | Value |
|----------|-------|
| **URL** | `http://localhost:3000` |
| **Username** | `${GRAFANA_ADMIN_USER}` (default: `admin`) |
| **Password** | `${GRAFANA_ADMIN_PASSWORD}` |

Credentials are set in `.env` at the repository root.

## Network

- Container name: `grafana`
- Network: `local-dev-network`
- From other containers: `http://grafana:3000`

## Add InfluxDB Data Source

1. Go to **Configuration** → **Data Sources** → **Add data source** → search for **Flight SQL**
2. Configure:
   - Host: `http://influxdb:8181`
   - No auth (local dev)

> **Note:** InfluxDB 3.x uses the Flight SQL protocol — use Grafana's **Flight SQL** data source type, not the legacy InfluxDB 2.x/Flux type.

## Related Services

- [InfluxDB](../influxdb/README.md) — Time series database
- [PostgreSQL](../postgresql/README.md) — Relational database
