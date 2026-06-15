# Portainer

Portainer Community Edition web UI for Docker management.

## Quick Start

```bash
make up-portainer    # from root (recommended)
# or: docker compose up -d
```

## Access

| Protocol | URL |
|----------|-----|
| HTTP | [http://localhost:9000](http://localhost:9000) |
| HTTPS | [https://localhost:9443](https://localhost:9443) |

First launch will prompt for admin password. Local Docker environment is accessible via socket mount.

## Network & Volumes

- Container name: `portainer`
- Network: `${NETWORK_NAME}` (default: `local-dev-network`)
- Persistent data: `portainer-data` volume
- Binds `/var/run/docker.sock` for local Docker daemon access

## Commands

```bash
docker compose logs -f    # View logs
docker compose restart     # Restart
docker compose down        # Stop
```

## Update

```bash
docker compose pull
docker compose up -d
```
