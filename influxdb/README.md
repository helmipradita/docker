# InfluxDB

InfluxDB 3 Core — time series database (version 3.9.3-core).

## Quick Start

```bash
make up-influxdb    # from root (recommended)
# or: docker compose up -d
```

## Connection Details

| Property | Value |
|----------|-------|
| **Host** | `localhost` (host) / `influxdb` (containers) |
| **Port** | `8181` |
| **Auth** | Disabled for local dev (`--without-auth`) |
| **URL** | `http://localhost:8181` |

All values are set in `.env` at the repository root (except port which is hardcoded).

## Tools

### CLI

```bash
# Query with SQL
docker exec -it influxdb influxdb3 query "SELECT * FROM <measurement>"

# Write data
docker exec -it influxdb influxdb3 write "measurement,tag=value field=1.0"

# Create admin token
docker exec -it influxdb influxdb3 create token --admin
```

### From Application

```env
INFLUX_URL=http://localhost:8181
# use admin token if auth is enabled
```

## Network

- Container name: `influxdb`
- Network: `local-dev-network`
- From other containers: `http://influxdb:8181`

## Grafana Integration

This InfluxDB works with Grafana. See [grafana/README.md](../grafana/README.md).

**Grafana Data Source (InfluxDB v3 using Flight SQL):**
- URL: `http://influxdb:8181`
- Auth: none (local dev)

## Data Management

```bash
# List databases
docker exec -it influxdb influxdb3 query "SHOW DATABASES"

# Query
docker exec -it influxdb influxdb3 query "SELECT * FROM <db>.<retention>.<measurement>" --database <db>
```

## Storage

- **Data directory:** `/var/lib/influxdb3` (persisted via `influxdb-data` volume)
- **Object store:** `file` (local disk)
- For production, switch to `s3`, `google`, or `azure` object store.
