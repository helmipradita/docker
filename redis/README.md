# Redis

In-memory data store for BullMQ job queues and caching.

## Quick Start

```bash
make up-redis    # from root (recommended)
# or: docker compose up -d
```

## Connection Details

| Property | Value |
|----------|-------|
| **Host** | `localhost` (host) / `redis` (containers) |
| **Port** | `${REDIS_PORT}` (default: 6379) |
| **Password** | `${REDIS_PASSWORD}` |
| **Database** | `0` |

All values are set in `.env` at the repository root.

## Tools

### Redis CLI

```bash
# Connect
docker exec -it redis redis-cli -a "$REDIS_PASSWORD"

# Commands
> PING
PONG
> KEYS *
```

### From Application

```env
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=<from .env>
```

### Redis Insight

See [redis-insight/README.md](../redis-insight/README.md)

## Network

- Container name: `redis`
- Network: `local-dev-network`

## BullMQ Queues

```bash
docker exec -it redis redis-cli -a "$REDIS_PASSWORD" KEYS "bull:*"
```
