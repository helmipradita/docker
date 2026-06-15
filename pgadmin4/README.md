# pgAdmin 4

Web-based administration UI for PostgreSQL.

## Quick Start

```bash
make up-pgadmin4    # from root (recommended)
# or: docker compose up -d
```

## Access

| Protocol | URL |
|----------|-----|
| HTTP | http://localhost:5050 |

### Default login

- **Email:** `${PGADMIN_DEFAULT_EMAIL}` (default: `admin@example.com`)
- **Password:** `${PGADMIN_DEFAULT_PASSWORD}`

Credentials are set in `.env` at the repository root.

## Connecting to PostgreSQL

A starter `servers.json` is mounted read-only with a preconfigured connection to the `postgres` container. After logging in:

1. Open "Servers" → "Local PostgreSQL"
2. Enter the database password (`${POSTGRES_PASSWORD}`) and optionally save it.

To add more servers, use the pgAdmin UI or edit `servers.json` and redeploy.

## Network & Volumes

- Container name: `pgadmin4`
- Network: `local-dev-network`
- Persistent data: `pgadmin-data` volume

## Commands

```bash
docker compose logs -f    # View logs
docker compose restart     # Restart
docker compose pull && docker compose up -d  # Update
```
