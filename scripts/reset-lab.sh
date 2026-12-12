#!/usr/bin/env bash
# meta-onion lab reset
# Safely rotates runtime staging artifacts and logs.
# Protects HiddenServiceDir keys unless explicit confirmation is provided.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

ENV_FILE="${REPO_DIR}/config/replica.env"
TOR_HS_DIR="/var/lib/tor/meta-onion"
if [[ -f "${ENV_FILE}" ]]; then
    set -a
    source "${ENV_FILE}"
    set +a
    TOR_HS_DIR="${TOR_HS_DIR:-/var/lib/tor/meta-onion}"
fi

ROTATE_KEYS=false
if [[ "${1:-}" == "--rotate-keys" ]]; then
    ROTATE_KEYS=true
fi

echo "[meta-onion] Resetting lab state..."

# Remove generated env if it matches the example
ENV_EXAMPLE="${REPO_DIR}/config/replica.env.example"
if [[ -f "${ENV_FILE}" ]] && [[ -f "${ENV_EXAMPLE}" ]] && diff -q "${ENV_FILE}" "${ENV_EXAMPLE}" >/dev/null 2>&1; then
    rm -f "${ENV_FILE}"
    echo "[clean] Removed generated config/replica.env"
fi

# Clear local logs
LOG_DIR="${REPO_DIR}/logs"
if [[ -d "${LOG_DIR}" ]]; then
    rm -rf "${LOG_DIR}"
    echo "[clean] Removed logs/"
fi

# Clear temporary Nginx cache if present
NGINX_CACHE="${REPO_DIR}/cache"
if [[ -d "${NGINX_CACHE}" ]]; then
    rm -rf "${NGINX_CACHE}"
    echo "[clean] Removed cache/"
fi

# Handle HiddenServiceDir keys
if [[ -d "${TOR_HS_DIR}" ]]; then
    if [[ "${ROTATE_KEYS}" == true ]]; then
        echo "[WARN] Rotating hidden service keys in ${TOR_HS_DIR}..."
        rm -rf "${TOR_HS_DIR:?}/"*
        echo "[clean] Hidden service keys rotated"
    else
        echo "[protect] Hidden service keys preserved in ${TOR_HS_DIR}"
        echo "[protect] Use --rotate-keys to remove hidden service keys"
    fi
fi

echo "[meta-onion] Lab reset complete."