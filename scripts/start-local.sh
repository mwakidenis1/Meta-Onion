#!/usr/bin/env bash
# meta-onion local pre-flight staging
# Starts a local HTTP server bound to 127.0.0.1 for staging before live onion deployment.
# Reads config/replica.env for binding and port settings.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

ENV_FILE="${REPO_DIR}/config/replica.env"
ENV_EXAMPLE="${REPO_DIR}/config/replica.env.example"

if [[ -f "${ENV_FILE}" ]]; then
    set -a
    source "${ENV_FILE}"
    set +a
elif [[ -f "${ENV_EXAMPLE}" ]]; then
    echo "[WARN] config/replica.env not found. Copying from example."
    cp "${ENV_EXAMPLE}" "${ENV_FILE}"
    set -a
    source "${ENV_FILE}"
    set +a
fi

HOST="${ONION_BIND_HOST:-127.0.0.1}"
PORT="${ONION_BIND_PORT:-8080}"
REPLICA_DIR="${REPO_DIR}/replica"

echo "[meta-onion] Staging local replica on http://${HOST}:${PORT}"
echo "[meta-onion] Serving from ${REPLICA_DIR}"
echo "[meta-onion] Deployment mode: ${DEPLOY_MODE:-staging}"

if command -v python3 &>/dev/null; then
    python3 -m http.server "${PORT}" --bind "${HOST}" --directory "${REPLICA_DIR}"
elif command -v python &>/dev/null; then
    python -m http.server "${PORT}" --bind "${HOST}" --directory "${REPLICA_DIR}"
else
    echo "[ERROR] No Python interpreter found. Install Python to run local staging."
    exit 1
fi