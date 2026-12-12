#!/usr/bin/env bash
# meta-onion live Tor v3 hidden service deployment
# Reads .env, validates torrc and nginx config, starts Tor and Nginx,
# and prints the generated v3 .onion address from HiddenServiceDir/hostname.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

ENV_FILE="${REPO_DIR}/config/replica.env"
if [[ ! -f "${ENV_FILE}" ]]; then
    echo "[ERROR] config/replica.env not found. Copy config/replica.env.example and populate values."
    exit 1
fi

set -a
source "${ENV_FILE}"
set +a

TOR_HS_DIR="${TOR_HS_DIR:-/var/lib/tor/meta-onion}"
TOR_CONTROL_PORT="${TOR_CONTROL_PORT:-9051}"
TOR_SOCKS_PORT="${TOR_SOCKS_PORT:-9050}"
DEPLOY_MODE="${DEPLOY_MODE:-staging}"

if [[ "${DEPLOY_MODE}" != "onion" ]]; then
    echo "[WARN] DEPLOY_MODE is not 'onion'. Run start-local.sh for staging instead."
    exit 0
fi

echo "[meta-onion] Deploying live Tor v3 hidden service..."

mkdir -p "${TOR_HS_DIR}"

# Validate Tor config
if command -v tor &>/dev/null; then
    echo "[meta-onion] Validating Tor configuration..."
    tor -f "${REPO_DIR}/config/torrc.sample" --verify-config 2>&1 || true
else
    echo "[ERROR] Tor binary not found. Install Tor to deploy a live hidden service."
    exit 1
fi

# Validate Nginx config
if command -v nginx &>/dev/null; then
    echo "[meta-onion] Validating Nginx configuration..."
    nginx -t 2>&1 || true
else
    echo "[WARN] Nginx binary not found. Nginx validation skipped."
fi

# Start Tor daemon
echo "[meta-onion] Starting Tor daemon..."
if command -v tor &>/dev/null; then
    tor -f "${REPO_DIR}/config/torrc.sample" --daemon 2>&1 || true
    sleep 5
fi

# Read generated .onion hostname
ONION_HOSTNAME_FILE="${TOR_HS_DIR}/hostname"
if [[ -f "${ONION_HOSTNAME_FILE}" ]]; then
    ONION_ADDRESS=$(cat "${ONION_HOSTNAME_FILE}")
    echo "[meta-onion] Hidden service address: ${ONION_ADDRESS}"
else
    echo "[WARN] Hidden service hostname not yet generated. Check ${TOR_HS_DIR}/hostname after Tor starts."
fi

# Start/reload Nginx
if command -v nginx &>/dev/null; then
    echo "[meta-onion] Starting/reloading Nginx..."
    nginx -s reload 2>&1 || nginx 2>&1 || true
fi

echo "[meta-onion] Live hidden service deployment complete."
echo "[meta-onion] Verify with: bash scripts/check-onion.sh"