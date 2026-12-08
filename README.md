# Modular Docker Development Stack

[![CI](https://github.com/helmipradita/docker/actions/workflows/ci.yml/badge.svg)](https://github.com/helmipradita/docker/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Modular **Docker Compose v2** (`include:`) stack providing 15 independent service definitions (19 containers) connected over a shared `local-dev-network` bridge for local development, databases, messaging, storage, reverse proxy routing, and observability.

---

## Architecture

```mermaid
flowchart TB
    Net["Docker Bridge: local-dev-network"]
    subgraph Data["Databases & Storage"]
        PG["PostgreSQL 18.4 (:5432)"]
        MySQL["MySQL 8.4 (:3307)"]
        Redis["Redis 8.8 (:6379)"]
        MinIO["MinIO S3 (:9001 API / :9002 UI)"]
    end
    subgraph Streaming["Messaging"]
        ZK["Zookeeper (:2181)"] --> Kafka["Kafka 8.2.1 (:9092/:9093)"]
        Kafka --> KafkaUI["Kafka UI (:8080)"]
    end
    subgraph Obs["Observability & Proxy"]
        Traefik["Traefik v3.3 (:80 / :8080 dashboard)"]
        Grafana["Grafana 13.0.2 (:3000 / grafana.localhost)"]
        Prom["Prometheus (:9091)"]
        NodeExp["Node Exporter (:9100)"]
        PGExp["Postgres Exporter (:9187)"]
        Influx["InfluxDB 3.9.3 (:8181 / influxdb.localhost)"]
    end
    subgraph Admin["Admin & Tools"]
        pgAdmin["pgAdmin 4 (:5050)"]
        RInsight["RedisInsight 3.4.2 (:5540)"]
        Portainer["Portainer CE (:9000 / :9443)"]
        Dozzle["Dozzle (:8888)"]
        WAHA["WAHA (:3232)"]
    end
    Data --- Net
    Streaming --- Net
    Obs --- Net
    Admin --- Net
```

---

## Service Catalog

| Service | Directory | Image / Version | Host Ports | Notes |
| :--- | :--- | :--- | :--- | :--- |
| PostgreSQL | `postgresql/` | `postgres:18.4-alpine` | `5432` | Uses `postgresql/init/01-init.sql` |
| pgAdmin 4 | `pgadmin4/` | `dpage/pgadmin4:9.15.0` | `5050` | Web DB admin |
| MySQL | `mysql/` | `mysql:8.4` | `3307` | Parameterized via `.env` (`MYSQL_*`) |
| Redis | `redis/` | `redis:8.8.0-alpine` | `6379` | Parameterized via `.env` (`REDIS_PASSWORD`) |
| RedisInsight | `redis-insight/` | `redis/redisinsight:3.4.2` | `5540` | Redis UI |
| Kafka + Zookeeper + UI | `kafka/` | `cp-kafka:8.2.1`, `cp-zookeeper:8.2.1`, `kafka-ui:v0.7.2` | `9092`, `9093`, `2181`, `8080` | See port `8080` note below |
| MinIO | `minio/` | `quay.io/minio/minio:latest` | `9001` (S3), `9002` (Console) | Parameterized via `.env` (`MINIO_*`) |
| Grafana | `grafana/` | `grafana:13.0.2` | `3000` | Traefik route `grafana.localhost` |
| Prometheus + Node Exporter | `prometheus/` | `prom/prometheus`, `prom/node-exporter` | `9091`, `9100` | Metrics collection |
| Postgres Exporter | `postgres-exporter/` | `prometheuscommunity/postgres-exporter:v0.19.1` | `9187` | PostgreSQL metrics |
| InfluxDB | `influxdb/` | `influxdb:3.9.3-core` | `8181` | Traefik route `influxdb.localhost` |
| Traefik | `traefik/` | `traefik:v3.3` | `80`, `8080` (dashboard) | Local reverse proxy (`--api.insecure=true`) |
| Portainer + Agent | `portainer/` | `portainer-ce:2.39.3`, `agent:2.39.3-alpine` | `9000`, `9443` | Container UI |
| Dozzle | `dozzle/` | `amir20/dozzle` | `8888` | Live container log viewer |
| WAHA | `waha/` | `devlikeapro/waha:2026.5.1` | `3232` | WhatsApp HTTP API |

> **Port `8080` Notice:** Both `kafka-ui` (`kafka/docker-compose.yml`) and the `traefik` dashboard (`traefik/docker-compose.yml`) bind host port `8080`. Run either `make up-kafka` or `make up-traefik` separately (or adjust the host port in one compose file before `make up-all`).

---

## Quick Start

```bash
git clone https://github.com/helmipradita/docker.git
cd docker

# Optional: customize Redis / MySQL / MinIO credentials
cp .env.example .env

# Create shared bridge network and verify prerequisites
make setup
make check

# Start only what you need (recommended)
make up-postgres
make up-redis
make up-grafana
```

Replace any `CHANGE_ME_*` placeholders in compose files (`postgresql/`, `pgadmin4/`, `grafana/`, `waha/`, `postgres-exporter/`) before running those services.

---

## Makefile Reference

| Target | Action |
| :--- | :--- |
| `make setup` | Create `local-dev-network` and display setup notes |
| `make network` | Create shared Docker bridge network if missing |
| `make check` | Run `./scripts/check-prerequisites.sh` |
| `make up-all` | Start all included services (`docker compose up -d`) |
| `make up-postgres` / `up-pgadmin4` / `up-postgres-exporter` | Start PostgreSQL stack |
| `make up-mysql` | Start MySQL |
| `make up-redis` / `up-redis-insight` | Start Redis / RedisInsight |
| `make up-kafka` | Start Zookeeper, Kafka, and Kafka UI |
| `make up-minio` | Start MinIO object storage |
| `make up-grafana` / `up-prometheus` / `up-influxdb` | Start monitoring & metrics stacks |
| `make up-traefik` / `up-portainer` / `up-dozzle` / `up-waha` | Start proxy, Docker UI, log viewer, or WAHA |
| `make stop-postgres` / `stop-redis` | Stop specific services |
| `make down` / `make logs` / `make logs-postgres` / `make ps` | Manage running containers & logs |
| `make clean` / `make clean-hard` | Stop & remove containers (`clean-hard` deletes volumes) |
| `make help` | Print available targets |

---

## License

MIT — see [LICENSE](LICENSE).
