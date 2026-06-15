# Docker Development Stack - Makefile
# Convenience commands wrapping docker compose

NETWORK_NAME ?= local-dev-network
COMPOSE ?= docker compose

# ---- Setup ----

.PHONY: setup
setup: ## One-time setup: create network, check prereqs
	@$(MAKE) network
	@echo "Setup complete. Run 'make up-<service>' or 'make up-all'"
	@echo "IMPORTANT: Edit docker-compose.yml files and change all CHANGE_ME_* values before running services"

.PHONY: network
network: ## Create the shared Docker network if it does not exist
	@docker network inspect $(NETWORK_NAME) >/dev/null 2>&1 || \
		(docker network create $(NETWORK_NAME) && echo "Network '$(NETWORK_NAME)' created")

.PHONY: check
check: ## Run pre-flight checks
	@./scripts/check-prerequisites.sh

# ---- Start services ----

.PHONY: up-all
up-all: network ## Start ALL services
	$(COMPOSE) up -d

.PHONY: up-postgres
up-postgres: network ## Start PostgreSQL
	$(COMPOSE) up postgres -d

.PHONY: up-pgadmin4
up-pgadmin4: network ## Start pgAdmin 4
	$(COMPOSE) up pgadmin4 -d

.PHONY: up-redis
up-redis: network ## Start Redis
	$(COMPOSE) up redis -d

.PHONY: up-redis-insight
up-redis-insight: network ## Start Redis Insight
	$(COMPOSE) up redis-insight -d

.PHONY: up-kafka
up-kafka: network ## Start Kafka + Zookeeper + Kafka UI
	$(COMPOSE) up zookeeper kafka kafka-ui -d

.PHONY: up-portainer
up-portainer: network ## Start Portainer + Portainer Agent
	$(COMPOSE) up portainer portainer-agent -d

.PHONY: up-grafana
up-grafana: network ## Start Grafana
	$(COMPOSE) up grafana -d

.PHONY: up-influxdb
up-influxdb: network ## Start InfluxDB
	$(COMPOSE) up influxdb -d

.PHONY: up-waha
up-waha: network ## Start WAHA (WhatsApp HTTP API)
	$(COMPOSE) up waha -d

.PHONY: up-postgres-exporter
up-postgres-exporter: network ## Start Postgres Exporter
	$(COMPOSE) up postgres-exporter -d

.PHONY: up-minio
up-minio: network ## Start MinIO (S3-compatible storage)
	$(COMPOSE) up minio -d

.PHONY: up-dozzle
up-dozzle: network ## Start Dozzle (log viewer)
	$(COMPOSE) up dozzle -d

.PHONY: up-mysql
up-mysql: network ## Start MySQL
	$(COMPOSE) up mysql -d

.PHONY: up-traefik
up-traefik: network ## Start Traefik (reverse proxy)
	$(COMPOSE) up traefik -d

.PHONY: up-prometheus
up-prometheus: network ## Start Prometheus + Node Exporter
	$(COMPOSE) up prometheus node-exporter -d

# ---- Stop services ----

.PHONY: down
down: ## Stop all services
	$(COMPOSE) down

.PHONY: stop-postgres
stop-postgres: ## Stop PostgreSQL only
	$(COMPOSE) stop postgres

.PHONY: stop-redis
stop-redis: ## Stop Redis only
	$(COMPOSE) stop redis

# ---- Utility ----

.PHONY: logs
logs: ## Tail logs from all services
	$(COMPOSE) logs -f

.PHONY: logs-postgres
logs-postgres: ## Tail logs from PostgreSQL
	$(COMPOSE) logs -f postgres

.PHONY: ps
ps: ## List running services
	$(COMPOSE) ps

.PHONY: clean
clean: ## Stop all services and remove containers (preserves volumes)
	$(COMPOSE) down --remove-orphans

.PHONY: clean-hard
clean-hard: ## WARNING: Stop services AND delete all volumes (DESTROYS DATA)
	$(COMPOSE) down -v --remove-orphans

.PHONY: help
help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
