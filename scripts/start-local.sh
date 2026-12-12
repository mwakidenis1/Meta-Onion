#!/usr/bin/env bash
# meta-onion local lab starter
# Starts a minimal local replica server for testing.
# Bind is restricted to 127.0.0.1 by default.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

ENV_FILE="${REPO_DIR}/config/replica.env"
ENV_EXAMPLE="${REPO_DIR}/config/replica.env.example"

# Load environment
if [[ -f "${ENV_FILE}" ]]; then
    set -a
    source "${ENV_FILE}"
    set +a
elif [[ -f "${ENV_EXAMPLE}" ]]; then
    echo "[WARN] config/replica.env not found. Using defaults from example."
    cp "${ENV_EXAMPLE}" "${ENV_FILE}"
fi

HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-8080}"
REPLICA_DIR="${REPO_DIR}/replica"

echo "[meta-onion] Starting local lab on http://${HOST}:${PORT}"
echo "[meta-onion] Serving from ${REPLICA_DIR}"

# Try python3 first, fall back to python
if command -v python3 &>/dev/null; then
    python3 -m http.server "${PORT}" --bind "${HOST}" --directory "${REPLICA_DIR}"
elif command -v python &>/dev/null; then
    python -m http.server "${PORT}" --bind "${HOST}" --directory "${REPLICA_DIR}"
else
    echo "[ERROR] No Python interpreter found. Install Python to run the local lab."
    exit 1
fi