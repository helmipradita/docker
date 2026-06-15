# RedisInsight

Redis GUI official dari Redis Labs untuk monitoring dan managing Redis databases.

## Quick Start

```bash
make up-redis-insight    # from root (recommended)
# or: docker compose up -d
```

Access: http://localhost:5540

### Connect to Redis

1. Open RedisInsight
2. Click "Add Redis Database" → "Add Database Manually"
3. Enter:
   - **Host**: `redis` (container name, same Docker network)
   - **Port**: 6379
   - **Password**: `${REDIS_PASSWORD}` (from `.env`)

## Commands

```bash
docker compose logs -f    # View logs
docker compose restart     # Restart
docker compose down -v     # Stop + delete data
docker compose pull && docker compose up -d  # Update
```

## Troubleshooting

### Cannot connect to Redis

Both containers must be on the same `local-dev-network`. Use container name `redis` as host.

Alternative hosts:
- Docker Desktop (Mac/Win): `host.docker.internal`
- Linux/WSL: `172.17.0.1`

### Port conflict

```bash
sudo lsof -i :5540
# Change REDIS_INSIGHT_PORT in .env, then restart
```

## Useful Links

- [RedisInsight Docs](https://redis.io/docs/latest/develop/tools/insight/)
- [RedisInsight GitHub](https://github.com/RedisInsight/RedisInsight)

## Tips

- `Ctrl + K` — Command palette
- `Ctrl + /` — Toggle CLI
- `Ctrl + B` — Browse keys
