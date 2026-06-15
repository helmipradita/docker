# Docker Development Stack

Koleksi Docker Compose services untuk local development environment. Semua service terhubung via shared Docker network, siap pakai kapan pun — tinggal `docker compose up <service> -d`.

Cocok sebagai "global infrastructure" yang bisa di-clone di device mana pun dan langsung dipake, tanpa setup manual per-service.

## Quick Start

```bash
# 1. Clone & masuk folder
git clone <repo-url> docker && cd docker

# 2. Setup satu kali (create network, check prereqs)
make setup

# 3. Edit docker-compose.yml files — ganti semua CHANGE_ME_* dengan password kamu
#    (ada di setiap folder service: postgresql/, redis/, dll)

# 4. Start service yang dibutuhin
make up-postgres          # PostgreSQL doang
make up-postgres up-redis # PostgreSQL + Redis
make up-all               # Semua service
```

Atau tanpa Makefile:
```bash
./create-network.sh
docker compose up postgres -d
docker compose up redis -d
```

## Services Available

| Service | Port | Container Name | Image | Start Command |
|---------|------|---------------|-------|---------------|
| **PostgreSQL** | 5432 | postgres | `postgres:18.4-alpine` | `make up-postgres` |
| **pgAdmin 4** | 5050 | pgadmin4 | `dpage/pgadmin4:9.15.0` | `make up-pgadmin4` |
| **Redis** | 6379 | redis | `redis:8.8.0-alpine` | `make up-redis` |
| **Redis Insight** | 5540 | redis-insight | `redis/redisinsight:3.4.2` | `make up-redis-insight` |
| **Kafka** | 9092, 9093 | kafka | `confluentinc/cp-kafka:8.2.1` | `make up-kafka` |
| **Zookeeper** | 2181 | zookeeper | `confluentinc/cp-zookeeper:8.2.1` | _(include with kafka)_ |
| **Kafka UI** | 8080 | kafka-ui | `provectuslabs/kafka-ui:v0.7.2` | _(include with kafka)_ |
| **Portainer** | 9000, 9443 | portainer | `portainer/portainer-ce:2.39.3` | `make up-portainer` |
| **Grafana** | 3000 | grafana | `grafana/grafana:13.0.2` | `make up-grafana` |
| **InfluxDB** | 8181 | influxdb | `influxdb:3.9.3-core` | `make up-influxdb` |
| **WAHA** | 3232 | waha | `devlikeapro/waha:2026.5.1` | `make up-waha` |
| **Postgres Exporter** | 9187 | postgres-exporter | `quay.io/prometheuscommunity/postgres-exporter:v0.19.1` | `make up-postgres-exporter` |
| **MinIO** | 9001, 9002 | minio | `quay.io/minio/minio:latest` | `make up-minio` |
| **Dozzle** | 8888 | dozzle | `amir20/dozzle:latest` | `make up-dozzle` |
| **MySQL** | 3307 | mysql | `mysql:8.4` | `make up-mysql` |
| **Traefik** | 80, 8080 | traefik | `traefik:v3.3` | `make up-traefik` |
| **Prometheus** | 9091 | prometheus | `prom/prometheus:latest` | `make up-prometheus` |
| **Node Exporter** | 9100 | node-exporter | `prom/node-exporter:latest` | _(include with prometheus)_ |

### Resource Limits

| Service | CPU | Memory |
|---------|-----|--------|
| **PostgreSQL** | 2.0 | 2G |
| **pgAdmin 4** | 0.5 | 512M |
| **Redis** | 0.5 | 512M |
| **Redis Insight** | 0.5 | 512M |
| **Zookeeper** | 0.5 | 512M |
| **Kafka** | 1.0 | 1G |
| **Kafka UI** | 0.5 | 512M |
| **Portainer** | 0.5 | 256M |
| **Portainer Agent** | 0.25 | 128M |
| **Grafana** | 0.5 | 1G |
| **InfluxDB** | 1.0 | 1G |
| **WAHA** | 0.5 | 512M |
| **Postgres Exporter** | 0.25 | 128M |
| **MinIO** | 0.5 | 512M |
| **Dozzle** | 0.25 | 128M |
| **MySQL** | 1.0 | 1G |
| **Traefik** | 0.25 | 128M |
| **Prometheus** | 0.5 | 512M |
| **Node Exporter** | 0.25 | 128M |

## Usage Scenarios

```
Database Stack:       make up-postgres up-pgadmin4
Cache Stack:          make up-redis up-redis-insight
Message Queue:        make up-kafka
Monitoring:           make up-grafana up-influxdb
Full Stack:           make up-all
Single Service:       docker compose up postgres -d
Storage & Logs:       make up-minio up-dozzle
Makeup Gateway:       make up-traefik
```

## Configuration

Semua konfigurasi langsung di-set di masing-masing `docker-compose.yml`. Gak ada `.env` — tinggal clone, ganti `CHANGE_ME_*` di file compose, jalanin.

Cara ganti password:
1. Buka `postgresql/docker-compose.yml` — ganti `CHANGE_ME_STRONG_PASSWORD_HERE`
2. Buka `redis/docker-compose.yml` — ganti password di `command` dan `healthcheck`
3. Buka service lain yang kamu pake — ganti `CHANGE_ME_*` sesuai service-nya
4. `docker compose up <service> -d`

## Network Architecture

Semua container terhubung ke network `local-dev-network`:

```
┌──────────────────────────────────────────────────────┐
│              local-dev-network                       │
│                                                      │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐          │
│  │ postgres │  │  redis   │  │  kafka   │          │
│  │  :5432   │  │  :6379   │  │  :9093   │          │
│  └──────────┘  └──────────┘  └──────────┘          │
│       ▲             ▲             ▲                 │
│       │             │             │                 │
│  ┌────┴───┐    ┌───┴─────┐  ┌───┴─────┐           │
│  │pgadmin4│    │redis-   │  │kafka-ui │           │
│  │ :5050  │    │insight  │  │ :8080   │           │
│  └────────┘    │ :5540   │  └─────────┘           │
│                └─────────┘                         │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐         │
│  │zookeeper │  │portainer │  │ grafana  │         │
│  │  :2181   │  │:9000/9443│  │  :3000   │         │
│  └──────────┘  └──────────┘  └──────────┘         │
│  ┌──────────┐  ┌──────────┐                       │
│  │ influxdb │  │  waha    │                       │
│  │  :8181   │  │  :3232   │                       │
│  └──────────┘  └──────────┘                       │
└──────────────────────────────────────────────────────┘
           │
      (port mapping — akses dari host via localhost)
           │
           ▼
      Docker Host: localhost:<port>
```

Container bisa saling komunikasi pake hostname (contoh: `postgres:5432`, `redis:6379`, `kafka:9093`).

## Makefile Reference

| Command | Description |
|---------|-------------|
| `make setup` | Create network, check prerequisites |
| `make network` | Create shared Docker network (idempotent) |
| `make check` | Run pre-flight checks |
| `make up-postgres` | Start PostgreSQL |
| `make up-pgadmin4` | Start pgAdmin 4 |
| `make up-redis` | Start Redis |
| `make up-redis-insight` | Start Redis Insight |
| `make up-kafka` | Start Kafka + Zookeeper + Kafka UI |
| `make up-portainer` | Start Portainer + Portainer Agent |
| `make up-grafana` | Start Grafana |
| `make up-influxdb` | Start InfluxDB |
| `make up-waha` | Start WAHA |
| `make up-postgres-exporter` | Start Postgres Exporter |
| `make up-all` | Start ALL services |
| `make down` | Stop all services |
| `make logs` | Tail logs from all services |
| `make ps` | List running services |
| `make clean` | Stop + remove containers (preserves data) |
| `make clean-hard` | Stop + delete volumes (⚠️ DESTROYS DATA) |

## Connection Details

### PostgreSQL
```
Host: localhost (from host) or postgres (from containers)
Port: 5432
Database: app_dev
Username: app_user
Password: (set in postgresql/docker-compose.yml)
```

### pgAdmin 4
```
URL: http://localhost:5050
Email: admin@example.com
Password: (set in pgadmin4/docker-compose.yml)
```

### Redis
```
Host: localhost (from host) or redis (from containers)
Port: 6379
Password: (set in redis/docker-compose.yml)
```

### Redis Insight
```
URL: http://localhost:5540
Connection to Redis:
  Host: redis
  Port: 6379
  Password: (set in redis/docker-compose.yml)
```

### Kafka
```
Bootstrap Server (host):      localhost:9092
Bootstrap Server (container): kafka:9093
Kafka UI:                     http://localhost:8080
Zookeeper:                    localhost:2181
```

### Portainer
```
HTTP:  http://localhost:9000
HTTPS: https://localhost:9443
```

### Postgres Exporter
```
Metrics URL: http://localhost:9187/metrics
Prometheus target: localhost:9187
```

## Common Operations

### Start All Services
```bash
make up-all
```

### Stop All Services
```bash
make down
```

### View Logs
```bash
make logs              # semua service
make logs-postgres     # PostgreSQL aja
docker compose logs -f <service>  # service tertentu
```

### Port Already in Use
```bash
# Cek siapa yang pake port
sudo lsof -i :<port>

# Ganti port di docker-compose.yml, restart
docker compose down
# edit port di <service>/docker-compose.yml
docker compose up <service> -d
```

## Project Structure

```
DOCKER/
├── docker-compose.yml             # Root entry point (include semua service)
├── Makefile                       # Convenience commands
├── create-network.sh              # Setup network (dipanggil otomatis)
├── install-docker.sh              # Instalasi Docker
├── CHANGELOG.md                   # Version bump history
│
├── scripts/
│   ├── check-prerequisites.sh     # Pre-flight check
│   └── setup.sh                   # One-time setup (alternatif Makefile)
│
├── postgresql/                    # PostgreSQL Database
│   ├── docker-compose.yml
│   ├── README.md
│   ├── create-db.sh
│   ├── delete-db.sh
│   ├── create-db-interactive.sh
│   └── init/
│       └── 01-init.sql
│
├── pgadmin4/                      # PostgreSQL Admin UI
│   ├── docker-compose.yml
│   ├── README.md
│   └── servers.json
│
├── redis/                         # Redis Server
│   ├── docker-compose.yml
│   └── README.md
│
├── redis-insight/                 # Redis Management UI
│   ├── docker-compose.yml
│   ├── README.md
│   ├── SETUP.md
│   ├── CONNECTION_GUIDE.md
│   └── start.sh
│
├── kafka/                         # Kafka + Zookeeper + UI
│   ├── docker-compose.yml
│   └── README.md
│
├── portainer/                     # Docker Management UI
│   ├── docker-compose.yml
│   └── README.md
│
├── grafana/                       # Grafana Monitoring
│   ├── docker-compose.yml
│   └── README.md
│
├── influxdb/                      # InfluxDB Time Series
│   ├── docker-compose.yml
│   └── README.md
│
├── waha/                          # WhatsApp HTTP API
│   ├── docker-compose.yml
│   └── README.md
│
├── minio/                         # S3-compatible Object Storage
│   └── docker-compose.yml
│
├── dozzle/                        # Docker Log Viewer
│   └── docker-compose.yml
│
├── mysql/                         # MySQL 8.4 Database
│   └── docker-compose.yml
│
├── traefik/                       # Reverse Proxy (localhost routing)
│   └── docker-compose.yml
│
├── prometheus/                    # Monitoring — Metrics + Node Exporter
│   ├── docker-compose.yml
│   └── prometheus.yml
│
└── postgres-exporter/             # PostgreSQL Metrics Exporter
    └── docker-compose.yml
```

## Security Notes

**⚠️ Setup ini untuk local development only!**

- Semua credentials langsung di `docker-compose.yml` — **ganti `CHANGE_ME_*` sebelum dipakai**
- Jangan gunakan credentials development ini di production!
- Password default (`CHANGE_ME_*`) adalah placeholder — WAJIB diganti sebelum service diakses dari luar

## Adding a New Service

1. Buat folder baru, taruh `docker-compose.yml` di dalamnya
2. Set semua environment variables langsung di compose (gak pake `.env`)
3. Tambah baris `include` di root `docker-compose.yml`
4. Tambah target `make` di `Makefile` (opsional)

## Troubleshooting

### Network Issues
```bash
docker network ls | grep local-dev-network
make network       # create if missing
```

### Container Not Starting
```bash
docker compose logs -f <service>
docker compose ps
docker compose restart <service>
```

### Port Already in Use
Edit port di `docker-compose.yml` service terkait, lalu restart.

## License

Private repository — for personal use only.
