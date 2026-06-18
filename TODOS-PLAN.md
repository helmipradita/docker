# 📋 Docker Development Stack — TODOs & Improvement Plan

> **Generated:** 2026-06-18
> **Project:** Docker Development Stack — koleksi 17+ service Docker Compose untuk local development environment

---

## 📊 Ringkasan Project

Semua service terhubung via **Docker network bersama (`local-dev-network`)** dengan konfigurasi langsung di masing-masing `docker-compose.yml`.

| Kategori | Service | Fungsi |
|---|---|---|
| **Database** | PostgreSQL 18.4 (Alpine), MySQL 8.4 | Relational DB |
| **Admin DB** | pgAdmin 4 | PostgreSQL admin UI |
| **Cache** | Redis 8.8 + Redis Insight 3.4 | In-memory cache |
| **Message Queue** | Kafka 8.2.1 + Zookeeper + Kafka UI | Event streaming |
| **Monitoring** | Grafana 13, Prometheus, Node Exporter, Postgres Exporter, InfluxDB 3 | Metrics + visualisasi |
| **Storage** | MinIO (S3-compatible) | Object storage |
| **Logging** | Dozzle | Docker log viewer |
| **Networking** | Traefik v3.3 | Reverse proxy |
| **Management** | Portainer CE | Docker UI |
| **Messaging** | WAHA (WhatsApp HTTP API) | WhatsApp integration |

---

## 🔴 HIGH PRIORITY — Masalah Keamanan Kritis

### 1. 🔥 Credentials Hardcoded & Masih Placeholder

Hampir semua service masih pakai placeholder `CHANGE_ME_*` atau password lemah yang **hardcoded langsung** di docker-compose.yml:

| Service | Masalah | Lokasi |
|---|---|---|
| **Redis** | `Password123!` — hardcoded di `command` dan `healthcheck` di 3 file berbeda | `redis/docker-compose.yml`, `redis-insight/start.sh`, `redis-insight/README.md` |
| **MySQL** | `root123`, `testpass123` — hardcoded langsung | `mysql/docker-compose.yml` |
| **MinIO** | `minioadmin` / `minioadmin123` — hardcoded | `minio/docker-compose.yml` |
| **Postgres Exporter** | Password di `DATA_SOURCE_NAME` masih placeholder | `postgres-exporter/docker-compose.yml` |
| **InfluxDB** | Auth dimatikan total (`--without-auth`) | `influxdb/docker-compose.yml` |
| **PostgreSQL** | `CHANGE_ME_STRONG_PASSWORD_HERE` — masih placeholder | `postgresql/docker-compose.yml` |
| **pgAdmin4** | `CHANGE_ME_STRONG_PASSWORD_HERE` — masih placeholder | `pgadmin4/docker-compose.yml` |
| **Grafana** | `CHANGE_ME_STRONG_PASSWORD_HERE` — masih placeholder | `grafana/docker-compose.yml` |
| **WAHA** | `CHANGE_ME_WAHA_API_KEY_HERE`, `CHANGE_ME_STRONG_PASSWORD_HERE` | `waha/docker-compose.yml` |
| **PostgreSQL init** | `exporter_secret_change_me` — masih placeholder | `postgresql/init/01-init.sql` |

- [x] Sudah diidentifikasi
- [ ] **Aksi:** Migrasi semua credentials ke `.env` file + buat `.env.example` sebagai template
- [ ] **Aksi:** Pastikan Redis password konsisten antara `command`, `healthcheck`, dan dokumentasi

### 2. 🔥 Traefik Dashboard Insecure Mode

- `--api.insecure=true` — dashboard bisa diakses via `http://localhost:8080/dashboard/` tanpa autentikasi.
- Aman untuk dev **hanya jika** port 8080 tidak terekspos ke jaringan eksternal.

- [x] Sudah diidentifikasi
- [ ] **Aksi:** Tambah basic auth atau matikan di production-like scenarios
- [ ] **Catatan:** Untuk dev murni di localhost masih OK

---

## 🟡 MEDIUM PRIORITY — Persistensi & Reliability

### 3. ⚠️ Volume Backup Strategy — NOL

Tidak ada mekanisme backup volume Docker sama sekali. Jika volume corrupt atau container terhapus, **data hilang permanen**.

- [x] Sudah diidentifikasi
- [ ] **Aksi:** Buat script backup untuk PostgreSQL (`pg_dump`) dan MySQL (`mysqldump`)
- [ ] **Aksi:** Jadwalkan cron job backup periodik ke folder host (`./backups/`)
- [ ] **Aksi:** Auto-cleanup backup lebih dari 30 hari
- [ ] **Catatan:** `sharecar_api_dump.sql` (12MB) ada di root — tandanya dump manual sudah dilakukan, tinggal automation

### 4. ⚠️ Healthcheck Belum Merata

| Service | Healthcheck | Resource Limits |
|---|---|---|
| PostgreSQL | ✅ Ada | ✅ 2 CPU / 2G |
| Redis | ✅ Ada | ✅ 0.5 CPU / 512M |
| Kafka | ✅ Ada | ✅ 1 CPU / 1G |
| MySQL | ✅ Ada | ✅ 1 CPU / 1G |
| MinIO | ✅ Ada | ✅ 0.5 CPU / 512M |
| Dozzle | ✅ Ada | ✅ 0.25 CPU / 128M |
| Redis Insight | ✅ Ada | ✅ 0.5 CPU / 512M |
| WAHA | ✅ Ada | ✅ 0.5 CPU / 512M |
| **pgAdmin4** | ✅ Ada | ✅ Ada |
| **Zookeeper** | ❌ Tidak ada | ✅ Ada |
| **Kafka UI** | ❌ Tidak ada | ✅ Ada |
| **Portainer** | ❌ Tidak ada | ✅ Ada |
| **Portainer Agent** | ❌ Tidak ada | ✅ Ada |
| **Grafana** | ❌ Tidak ada | ✅ Ada |
| **Prometheus** | ❌ Tidak ada | ✅ Ada |
| **Node Exporter** | ❌ Tidak ada | ✅ Ada |
| **Traefik** | ❌ Tidak ada | ✅ Ada |
| **InfluxDB** | ❌ Tidak ada | ✅ Ada |
| **Postgres Exporter** | ❌ Tidak ada | ✅ Ada |

- [x] Sudah diidentifikasi
- [ ] **Aksi:** Tambah healthcheck untuk semua service yang belum punya
- [ ] **Aksi:** Pastikan `deploy.resources.limits` untuk semua service

### 5. ⚠️ Restart Policy — Startup Order Tidak Terjamin

Semua pakai `restart: unless-stopped` — konsisten dan bagus. Tapi tidak ada `depends_on` dengan kondisi healthcheck, jadi:

- Kafka bisa start sebelum Zookeeper siap
- Postgres Exporter bisa start sebelum PostgreSQL siap
- Kafka UI bisa start sebelum Kafka siap

- [x] Sudah diidentifikasi
- [ ] **Aksi:** Tambah `depends_on:` dengan `condition: service_healthy` untuk service yang dependen
- [ ] **Aksi:** Prioritaskan: Zookeeper → Kafka → Kafka UI, PostgreSQL → Postgres Exporter, PostgreSQL → pgAdmin4

---

## 🟢 LOW PRIORITY — Rapi & Developer Experience

### 6. 📝 Docker Compose Profiles

Saat ini **Makefile** jadi workaround untuk grouping service. Dengan **Compose profiles**, Docker native bisa handle ini:

```yaml
services:
  postgres:
    profiles: ["db", "full"]
  pgadmin4:
    profiles: ["db", "full"]
  mysql:
    profiles: ["db", "full"]
  redis:
    profiles: ["cache", "full"]
  redis-insight:
    profiles: ["cache", "full"]
  kafka:
    profiles: ["queue", "full"]
  zookeeper:
    profiles: ["queue", "full"]
  kafka-ui:
    profiles: ["queue", "full"]
  grafana:
    profiles: ["monitoring", "full"]
  prometheus:
    profiles: ["monitoring", "full"]
  node-exporter:
    profiles: ["monitoring", "full"]
  postgres-exporter:
    profiles: ["monitoring", "full"]
  influxdb:
    profiles: ["monitoring", "full"]
  portainer:
    profiles: ["management", "full"]
  dozzle:
    profiles: ["management", "full"]
  traefik:
    profiles: ["infra", "full"]
  minio:
    profiles: ["storage", "full"]
  waha:
    profiles: ["messaging", "full"]
```

Lalu: `docker compose --profile db --profile cache up -d` — tanpa Makefile.

- [x] Sudah diidentifikasi
- [ ] **Aksi:** Implementasi Compose profiles
- [ ] **Aksi:** Update Makefile untuk dual-support (tetap jalan via Makefile atau langsung compose)

### 7. 📝 Traefik Labels Tidak Konsisten

Hanya **Grafana** dan **InfluxDB** yang punya Traefik labels. Service lain tidak bisa diakses via `*.localhost`:

| Service | Traefik Labels | Bisa via localhost |
|---|---|---|
| Grafana | ✅ `grafana.localhost` | ✅ Ya |
| InfluxDB | ✅ `influxdb.localhost` | ✅ Ya |
| Prometheus | ❌ Tidak ada | ❌ Tidak, harus `:9091` |
| Kafka UI | ❌ Tidak ada | ❌ Tidak, harus `:8080` |
| pgAdmin4 | ❌ Tidak ada | ❌ Tidak, harus `:5050` |
| MinIO Console | ❌ Tidak ada | ❌ Tidak, harus `:9002` |
| Redis Insight | ❌ Tidak ada | ❌ Tidak, harus `:5540` |
| Portainer | ❌ Tidak ada | ❌ Tidak, harus `:9000` |
| Dozzle | ❌ Tidak ada | ❌ Tidak, harus `:8888` |
| WAHA | ❌ Tidak ada | ❌ Tidak, harus `:3232` |

- [x] Sudah diidentifikasi
- [ ] **Aksi:** Tambah Traefik labels untuk semua service yang punya Web UI
- [ ] **Aksi:** Document semua route di README

### 8. 📝 Dokumentasi — Sudah Baik, Bisa Lebih Baik

**✅ Yang sudah baik:**
- README.md sangat komprehensif dengan tabel service, port, dan usage scenarios
- CHANGELOG.md rapi dan terstruktur
- ASCII diagram network architecture
- Per-service README.md di setiap subfolder

**⛔ Yang kurang:**
- Tidak ada **Architecture Decision Records (ADR)** — kenal `traefik` dipilih, kenapa InfluxDB 3, dll.
- Tidak ada **diagram visual** arsitektur (bisa pakai draw.io)
- Tidak ada file `CONTRIBUTING.md` atau `DEVELOPMENT.md` (meski private repo, berguna untuk diri sendiri nanti)

- [x] Sudah diidentifikasi
- [ ] **Aksi:** Buat diagram arsitektur visual (draw.io)
- [ ] **Aksi:** Buat ADR untuk keputusan arsitektur penting

### 9. 📝 Environment per-Service Belum Terisolasi

Semua service di network yang sama, tapi beberapa service menggunakan konfigurasi yang tidak konsisten antar file:

- Redis password ditulis manual di 3 file berbeda (compose, healthcheck, dokumentasi)
- PostgreSQL init.sql punya password sendiri untuk exporter user
- Tidak ada single source of truth untuk credentials

- [x] Sudah diidentifikasi
- [ ] **Aksi:** Saat migrasi ke `.env`, pastikan 1 file `.env` di root menjadi single source of truth

---

## 💡 Saran Arsitektur & Fitur Baru

### 10. 🚀 Tambahkan Service Baru

| Service | Priority | Alasan |
|---|---|---|
| **MongoDB** | 🟡 Sedang | Sangat umum untuk dev Node.js/Python, banyak project butuh NoSQL |
| **Mailpit** | 🟡 Sedang | Email testing untuk dev — mencegah kirim email beneran |
| **Adminer** | 🟢 Ringan | Alternatif universal DB admin — 1 tool untuk PostgreSQL, MySQL, dll (lebih ringan dari pgAdmin) |
| **Elasticsearch + Kibana** | 🟢 Ringan | Log aggregation / full-text search |
| **Keycloak / Authentik** | 🟢 Ringan | Identity & Access Management |

- [ ] **Aksi:** Tambah MongoDB dengan volume persisten
- [ ] **Aksi:** Tambah Mailpit untuk email testing
- [ ] **Aksi:** Tambah Adminer sebagai universal DB admin

### 11. 🚀 Script Otomatisasi

- [ ] **Aksi:** Buat `scripts/backup.sh` — backup PostgreSQL + MySQL ke `./backups/` dengan timestamp
- [ ] **Aksi:** Buat `scripts/prune.sh` — cleanup volume/image/tag yang tidak dipakai
- [ ] **Aksi:** Buat `scripts/healthcheck-all.sh` — cek status semua service dari 1 perintah

### 12. 🚀 Network Isolation

Saat ini semua service di **1 network** (`local-dev-network`). Untuk development scale, pertimbangkan network isolation:

```
local-dev-network (ingress — Traefik di sini)
├── db-network        PostgreSQL, MySQL, pgAdmin4, Adminer
├── cache-network     Redis, Redis Insight
├── message-network   Kafka, Zookeeper
├── monitoring-network Grafana, Prometheus, InfluxDB, Node/Postgres Exporter
└── storage-network   MinIO
```

Traefik sebagai **ingress controller** — satu-satunya yang punya port binding ke host, service lain hanya bisa diakses via Traefik.

- [ ] **Aksi:** Desain ulang network topology (opsional — untuk scale lebih besar)
- [ ] **Catatan:** Ini mungkin over-engineering untuk dev setup saat ini

---

## 📋 MASTER TODO LIST

### 🔴 Phase 1 — Keamanan & Data Safety (HIGH)

- [ ] **1.1** Migrasi semua credentials ke `.env` root + `.env.example`
- [ ] **1.2** Ganti Redis hardcoded password dengan variabel
- [ ] **1.3** Ganti MySQL hardcoded password dengan variabel
- [ ] **1.4** Ganti MinIO hardcoded password dengan variabel
- [ ] **1.5** Ganti Postgres Exporter placeholder
- [ ] **1.6** Ganti PostgreSQL init.sql exporter password
- [ ] **1.7** Buat backup script untuk PostgreSQL + MySQL
- [ ] **1.8** Setup cron job backup periodik
- [ ] **1.9** Tambah `depends_on` dengan healthcheck condition

### 🟡 Phase 2 — Reliability & UX (MEDIUM)

- [ ] **2.1** Tambah healthcheck untuk: Prometheus, Node Exporter, Traefik, InfluxDB, Postgres Exporter, Kafka UI, Zookeeper
- [ ] **2.2** Implementasi Docker Compose profiles
- [ ] **2.3** Tambah Traefik labels untuk semua service web UI
- [ ] **2.4** Update README dengan route Traefik yang baru
- [ ] **2.5** Update Makefile untuk dual-support (profiles + existing)

### 🟢 Phase 3 — Enhancement (LOW)

- [ ] **3.1** Tambah MongoDB service
- [ ] **3.2** Tambah Mailpit service
- [ ] **3.3** Tambah Adminer service
- [ ] **3.4** Buat diagram arsitektur visual (draw.io)
- [ ] **3.5** Buat `scripts/healthcheck-all.sh`
- [ ] **3.6** Buat `scripts/prune.sh`
- [ ] **3.7** Review dan update semua per-service README

---

## 📊 Prioritas Grid

```
                     HIGH IMPACT
                         │
                         │
     🔴 1.1-1.6     🔴 1.7-1.9
     (Credentials)   (Backup)
         │                 │
         ▼                 ▼
    LOW EFFORT ────────────────────── HIGH EFFORT
         ▲                 ▲
                         
     🟢 2.3          🟡 2.2
     (Traefik        (Compose
      labels)         profiles)
         │                 │
         │                 │
                    LOWER IMPACT
```

| Priority | Item | Effort | Impact | Phase |
|---|---|---|---|---|
| 🔴 Kritis | Migrasi credentials ke `.env` + `.env.example` | Sedang | 🔥 Keamanan | 1 |
| 🔴 Kritis | Backup automation untuk volume data | Kecil | 🔥 Data safety | 1 |
| 🔴 Kritis | `depends_on` healthcheck conditions | Kecil | 🔥 Reliability | 1 |
| 🟡 Sedang | Healthcheck yang hilang | Kecil | Reliability | 2 |
| 🟡 Sedang | Docker Compose profiles | Sedang | UX | 2 |
| 🟡 Sedang | Traefik labels untuk semua service | Kecil | Konsistensi | 2 |
| 🟢 Ringan | Add MongoDB, Mailpit, Adminer | Sedang | Completeness | 3 |
| 🟢 Ringan | Diagram arsitektur + ADR | Kecil | Documentation | 3 |
| 🟢 Ringan | Script otomatisasi (backup, prune, healthcheck) | Kecil | DX | 3 |

---

*Plan ini akan diupdate seiring progres implementasi. Centang checklist saat selesai.*
