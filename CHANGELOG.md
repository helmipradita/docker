# Changelog

All notable changes to this project will be documented in this file.

## [2.1.0] - 2026-06-15

### Changed
- **InfluxDB** upgraded from `2.9.1` to `3.9.3-core` (InfluxDB 3 Core)
  - Port changed from `8086` → `8181`
  - Object store: `file` (local disk)
  - Auth disabled for local dev (`--without-auth`)
  - Configuration migrated from `DOCKER_INFLUXDB_INIT_*` env vars to `INFLUXDB3_*` variables

### Removed
- **All `.env` and `.env.example` files deleted** — config is now directly in each `docker-compose.yml` only
  - Root `.env` (58 lines of unused values)
  - Symlink `.env` files in all 10 service subfolders
  - `.env.example` files in 8 service subfolders (git-ignored accordingly)
  - Updated `.gitignore` to not reference `.env` patterns (deprecated)
  - `scripts/check-prerequisites.sh` updated: no longer checks for `.env` files, warns on legacy found, port InfluxDB corrected to `8181`

---

## [2.0.0] - 2026-06-12

### Added
- Root `docker-compose.yml` entry point with `include` directives for all services
- `Makefile` with convenience commands (`make up-postgres`, `make setup`, `make up-all`, etc.)
- `scripts/setup.sh` for one-time setup (alternatif tanpa Makefile)
- Single `.env` configuration file for all services (root level)
- `.env` symlinks in service subdirectories for backward compatibility
- `docker-compose.override.yml` to `.gitignore`

### Changed
- All service `docker-compose.yml` files now read configuration from root `.env` via `env_file: ../.env`
- All hardcoded credentials replaced with `${VAR}` references (passwords have no defaults — compose errors if unset)
- `postgresql/init/01-init.sql` now includes exporter user for Prometheus metrics
- `README.md` rewritten for new global-infrastructure UX: clone → edit `.env` → `make up-<service>`

### Removed
- `CONTRIBUTING.md` — tidak relevan untuk personal repo
- `plans/` directory — old improvement plan artifacts
- `redis-insight/SETUP.md` and `redis-insight/CONNECTION_GUIDE.md` — redundant with README

### Fixed
- Redis `command` env var escaping with `$${REDIS_PASSWORD}` pattern
- All healthchecks now reference env vars properly (`CMD-SHELL` for variable expansion)

---

## [1.0.0] - 2025-02-14

### Added
- Initial release of Docker Development Stack
- PostgreSQL 15 database with pgAdmin 4
- Redis 7 with RedisInsight GUI
- Apache Kafka 7.5.0 with Zookeeper and Kafka UI
- Portainer 2.33.5 for Docker management
- Grafana 11.1.0 for monitoring
- InfluxDB 2.7.5 for time series data
- WAHA for WhatsApp HTTP API
- PostgreSQL Exporter for Prometheus metrics
- Shared Docker network (`local-dev-network`)
- Helper scripts for database management
