#!/usr/bin/env bash
# meta-onion .onion / local health checker
# Verifies local services and expected routes are responding.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

ENV_FILE="${REPO_DIR}/config/replica.env"
if [[ -f "${ENV_FILE}" ]]; then
    set -a
    source "${ENV_FILE}"
    set +a
fi

HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-8080}"
BASE_URL="http://${HOST}:${PORT}"

echo "[meta-onion] Checking local health at ${BASE_URL}"

FAIL=0

check_route() {
    local path="$1"
    local label="$2"
    local code
    code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}${path}" 2>/dev/null || echo "000")
    if [[ "${code}" == "200" ]]; then
        echo "[OK] ${label} (${path}) -> ${code}"
    else
        echo "[FAIL] ${label} (${path}) -> ${code}"
        FAIL=1
    fi
}

check_route "/" "Home"
check_route "/pages/status.html" "Status page"
check_route "/directory.json" "Directory JSON"

if command -v tor &>/dev/null; then
    echo "[INFO] Tor binary found. Hidden service check skipped (requires running torrc)."
else
    echo "[INFO] Tor not installed. Local-only check complete."
fi

if [[ "${FAIL}" -eq 0 ]]; then
    echo "[meta-onion] All checks passed."
    exit 0
else
    echo "[meta-onion] Some checks failed."
    exit 1
fi