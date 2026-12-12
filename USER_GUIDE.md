# meta-onion User Guide

## Overview

meta-onion is a real Tor v3 `.onion` hidden service orchestration system. It supports two deployment modes:

- **staging** — local pre-flight testing bound to `127.0.0.1`
- **onion** — live Tor v3 hidden service with Nginx upstream

## 🚫 Deployment Notice

This project is designed for **local Tor hidden service deployment only** — not for Vercel, Netlify, GitHub Pages, or any clearnet host. It requires Nginx + Tor running locally on `127.0.0.1:8080`. Deploying to Vercel will fail because the project structure is not a Vercel-compatible web app.

**Requirements:** Linux (recommended), Tor, Nginx, curl

**To run locally:**

Open the home page directly in your browser:
```
file:///C:/Users/Denis/Desktop/meta%20onion/replica/index.html
```

Or serve via local HTTP server (Git Bash):
```bash
"C:\Program Files\Git\bin\bash.exe" -lc "cd '/c/Users/Denis/Desktop/meta onion' && bash scripts/start-local.sh"
```
Then visit `http://127.0.0.1:8080`

Do **not** deploy this to Vercel — it's a local lab/testing kit for `.onion` hidden services.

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

## Live Tor v3 Hidden Service Deployment (WSL2 Ubuntu)

On Windows 11, run the real Tor v3 hidden service through WSL2 Ubuntu so Tor and Nginx operate on Linux while the repository lives on your Windows Desktop.

### Step 1 — Install WSL2 Ubuntu

Open PowerShell as Administrator:

```powershell
wsl --install -d Ubuntu
```

Restart Windows if requested, then open Ubuntu from the Start menu.

### Step 2 — Install required services

Inside the Ubuntu terminal:

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y tor nginx python3 curl
```

Verify installations:

```bash
tor --version
nginx -v
python3 --version
```

### Step 3 — Open Meta-Onion from Ubuntu

Your Windows Desktop folder is accessible inside WSL:

```bash
cd "/mnt/c/Users/Denis/Desktop/meta onion"
ls scripts
ls config
ls mods/presets
```

### Step 4 — Configure live mode

```bash
cp -n config/replica.env.example config/replica.env
nano config/replica.env
```

Set:

```ini
DEPLOY_MODE=onion
ACTIVE_PRESET=onion-live
```

Save with `Ctrl+O`, `Enter`, then `Ctrl+X`.

### Step 5 — Inspect the live deployment script

Before launching, review:

```bash
sed -n '1,240p' scripts/deploy-onion.sh
cat mods/presets/onion-live.json
```

### Step 6 — Deploy the live hidden service

```bash
bash scripts/deploy-onion.sh
bash scripts/check-onion.sh
bash tests/smoke-check.sh
```

A successful deployment:
1. Starts the Tor daemon
2. Creates a persistent Tor v3 hidden-service identity
3. Configures the onion-to-local-service port mapping
4. Starts Nginx reverse proxy to the local application
5. Generates a `.onion` hostname
6. Passes health checks

The generated hostname file contains your `.onion` address; private key files must remain secret.

### Step 7 — Access your live website

Retrieve the generated address:

```bash
sudo find /var/lib/tor -name hostname -type f
cat /var/lib/tor/meta-onion/hostname
```

Open the resulting `.onion` address in Tor Browser.

Your computer must remain powered on, connected to the internet, and running Tor for the service to remain available.