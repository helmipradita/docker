# PostgreSQL Database

PostgreSQL database server for local development.

## Quick Start

```bash
# From root (recommended)
make up-postgres

# Or from this directory (with .env configured)
docker compose up -d
```

## Connection Details

| Property | Value |
|----------|-------|
| **Host** | `localhost` (host) / `postgres` (containers) |
| **Port** | `${POSTGRES_PORT}` (default: 5432) |
| **Database** | `${POSTGRES_DB}` |
| **User** | `${POSTGRES_USER}` |
| **Password** | `${POSTGRES_PASSWORD}` |

All values are set in `.env` at the repository root.

## Network

- Container name: `postgres`
- Network: `local-dev-network`

## Database Management Scripts

### Interactive Database Creator

```bash
./create-db-interactive.sh
```

Interactive script with validation, user/database creation, and Prisma URL output.

### Quick Create

```bash
./create-db.sh <database_name> <user_name> <password>
```

### Delete Database

```bash
./delete-db.sh <database_name> <user_name>
```

## Initialization

Scripts in `./init/` run automatically on first startup:
- `01-init.sql` — Extensions (uuid-ossp, pgcrypto), timezone, exporter user
