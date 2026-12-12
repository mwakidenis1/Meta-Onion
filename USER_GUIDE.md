# meta-onion User Guide

## Overview

meta-onion is a real Tor v3 `.onion` hidden service orchestration system. It supports two deployment modes:

- **staging** — local pre-flight testing bound to `127.0.0.1`
- **onion** — live Tor v3 hidden service with Nginx upstream

## Prerequisites

- Tor (`tor`) for live hidden service deployment
- Nginx (`nginx`) for web serving
- Python 3 for local staging server
- `curl` for health and leak verification

## Configuration

Copy `config/replica.env.example` to `config/replica.env` and populate:

| Variable | Description | Example |
|----------|-------------|---------|
| `TOR_HS_DIR` | Hidden service directory for keys and hostname | `/var/lib/tor/meta-onion/` |
| `ONION_BIND_HOST` | Nginx bind host (loopback only) | `127.0.0.1` |
| `ONION_BIND_PORT` | Nginx bind port | `8080` |
| `DEPLOY_MODE` | `staging` or `onion` | `onion` |
| `ACTIVE_PRESET` | `minimal-replica` or `onion-live` | `onion-live` |

## Deployment

### Staging mode

```bash
cp config/replica.env.example config/replica.env
# Set DEPLOY_MODE=staging in config/replica.env
bash scripts/start-local.sh
```

Visit `http://127.0.0.1:8080` in your browser.

### Live hidden service mode

```bash
cp config/replica.env.example config/replica.env
# Set DEPLOY_MODE=onion, ACTIVE_PRESET=onion-live
bash scripts/deploy-onion.sh
```

The generated v3 `.onion` address prints from `$TOR_HS_DIR/hostname`.

Verify with:

```bash
bash scripts/check-onion.sh
bash tests/smoke-check.sh
```

## Service endpoints

| Path | Description |
|------|-------------|
| `/` | Hidden service node home page |
| `/pages/status.html` | Live telemetry dashboard |
| `/directory.json` | Service directory (JSON) |
| `/api/directory` | API directory with live `.onion` address |

## Reset

Clear runtime artifacts while protecting hidden service keys:

```bash
bash scripts/reset-lab.sh
```

Rotate hidden service keys (destroys keys in `HiddenServiceDir`):

```bash
bash scripts/reset-lab.sh --rotate-keys
```

## Safety rules

- Never commit `.env`, private keys, or `.onion` hostnames to Git
- Bind all services to `127.0.0.1` only
- Use Tor Browser to verify `.onion` routes
- Strictly educational and authorized local lab testing only