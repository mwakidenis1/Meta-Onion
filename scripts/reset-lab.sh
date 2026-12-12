#!/usr/bin/env bash
# meta-onion lab reset
# Resets local lab state: clears logs, temp files, and generated configs.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "[meta-onion] Resetting lab state..."

# Remove generated env if it matches the example
ENV_FILE="${REPO_DIR}/config/replica.env"
ENV_EXAMPLE="${REPO_DIR}/config/replica.env.example"
if [[ -f "${ENV_FILE}" ]] && [[ -f "${ENV_EXAMPLE}" ]] && diff -q "${ENV_FILE}" "${ENV_EXAMPLE}" >/dev/null 2>&1; then
    rm -f "${ENV_FILE}"
    echo "[clean] Removed generated config/replica.env"
fi

# Clear any local logs
LOG_DIR="${REPO_DIR}/logs"
if [[ -d "${LOG_DIR}" ]]; then
    rm -rf "${LOG_DIR}"
    echo "[clean] Removed logs/"
fi

echo "[meta-onion] Lab reset complete."