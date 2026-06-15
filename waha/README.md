# WAHA - WhatsApp HTTP API

WAHA (WhatsApp HTTP API) untuk mengirim dan menerima pesan WhatsApp via REST API.

## Quick Start

```bash
make up-waha    # from root (recommended)
# or: docker compose up -d
```

WAHA bisa langsung dijalankan tanpa konfigurasi tambahan. API key dan dashboard credentials diatur di `.env`.

## Access

- Dashboard: http://localhost:3232/dashboard
- API Base: http://localhost:3232/api
- API Key: `${WAHA_API_KEY}` (set in `.env`)

## Basic Usage

### 1. Create Session

```bash
curl -X POST http://localhost:3232/api/sessions \
  -H "Content-Type: application/json" \
  -d '{"name": "default"}'
```

### 2. Scan QR Code

Via dashboard (http://localhost:3232/dashboard) atau API:

```bash
curl http://localhost:3232/api/sessions/default/qr
```

Scan dengan WhatsApp: Menu → Linked Devices → Link a Device

### 3. Send Message

```bash
curl -X POST http://localhost:3232/api/sendText \
  -H "Content-Type: application/json" \
  -d '{"session": "default", "chatId": "6281234567890@c.us", "text": "Hello!"}'
```

Jika WAHA_API_KEY diset, tambahkan header: `-H "X-Api-Key: ${WAHA_API_KEY}"`

## Network

- Container name: `waha`
- Network: `local-dev-network`
- Port: `${WAHA_PORT}` (default: 3232, maps to container port 3000)

## Data Persistence

Session data disimpan di volume `waha-sessions`.

```bash
# Backup
docker run --rm -v waha-sessions:/data -v $(pwd):/backup alpine tar czf /backup/waha-sessions-backup.tar.gz -C /data .

# Restore
docker run --rm -v waha-sessions:/data -v $(pwd):/backup alpine tar xzf /backup/waha-sessions-backup.tar.gz -C /data
```

## API Endpoints

- `POST /api/sessions` — Create session
- `GET /api/sessions` — List sessions
- `GET /api/sessions/{name}/qr` — Get QR code
- `POST /api/sendText` — Send text
- `DELETE /api/sessions/{name}` — Delete session

Full docs: https://waha.devlike.pro/docs/

## Security

⚠️ Untuk production: set `WAHA_API_KEY` di `.env`, gunakan reverse proxy dengan HTTPS, dan batasi akses port 3232.

## License

WAHA gratis untuk penggunaan personal. Untuk komersial, lihat [WAHA license](https://waha.devlike.pro/docs/overview/licensing).
