# Security Policy

## Reporting a Vulnerability

If you discover a security issue in this repository, please email **helmipraditaa@gmail.com** instead of opening a public issue.

## Local Development Security Notes

- Every compose stack is configured for **local development on localhost**, not production exposure.
- Replace default/placeholder values (`CHANGE_ME_*` in compose files and defaults in `.env.example`) before sharing your environment or binding ports externally.
- Never expose `--api.insecure=true` (Traefik dashboard) or `--without-auth` (InfluxDB) on public interfaces.
- Keep `.env` files untracked (enforced by `.gitignore`).
