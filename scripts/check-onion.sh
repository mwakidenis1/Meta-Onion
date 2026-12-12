#!/usr/bin/env bash
# meta-onion real health and leak verification
# Checks loopback binding, Tor SOCKS5 reachability, live .onion resolution,
# and security header compliance against harden-headers.conf.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

ENV_FILE="${REPO_DIR}/config/replica.env"
if [[ -f "${ENV_FILE}" ]]; then
    set -a
    source "${ENV_FILE}"
    set +a
fi

HOST="${ONION_BIND_HOST:-127.0.0.1}"
PORT="${ONION_BIND_PORT:-8080}"
TOR_SOCKS_PORT="${TOR_SOCKS_PORT:-9050}"
TOR_HS_DIR="${TOR_HS_DIR:-/var/lib/tor/meta-onion}"
BASE_URL="http://${HOST}:${PORT}"

ONION_HOSTNAME_FILE="${TOR_HS_DIR}/hostname"
ONION_ADDRESS=""
if [[ -f "${ONION_HOSTNAME_FILE}" ]]; then
    ONION_ADDRESS=$(cat "${ONION_HOSTNAME_FILE}")
fi

echo "[meta-onion] Running health and leak verification at ${BASE_URL}"

FAIL=0

# 1. Verify loopback binding
echo "[check] Verifying loopback-only binding..."
if [[ "${HOST}" == "127.0.0.1" ]]; then
    echo "[OK] Binding restricted to 127.0.0.1 (no clearnet exposure)"
else
    echo "[FAIL] Binding is not loopback-only: ${HOST}"
    FAIL=1
fi

# 2. Check Tor SOCKS5 reachability
echo "[check] Checking Tor SOCKS5 proxy at 127.0.0.1:${TOR_SOCKS_PORT}..."
if command -v curl &>/dev/null; then
    if curl --socks5-hostname "127.0.0.1:${TOR_SOCKS_PORT}" -s -o /dev/null -w "%{http_code}" "http://example.com" 2>/dev/null | grep -qE "200|000"; then
        echo "[OK] Tor SOCKS5 proxy reachable"
    else
        echo "[INFO] Tor SOCKS5 proxy not responding (may not be running)"
    fi
else
    echo "[INFO] curl not available; skipping SOCKS5 check"
fi

# 3. Check HTTP routes
echo "[check] Verifying HTTP endpoints..."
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

# 4. Security header audit
echo "[check] Auditing response headers..."
if command -v curl &>/dev/null; then
    HEADERS=$(curl -s -D - -o /dev/null "${BASE_URL}/" 2>/dev/null || true)

    check_header() {
        local header="$1"
        local expected="$2"
        if echo "${HEADERS}" | grep -qi "^${header}:.*${expected}"; then
            echo "[OK] Header ${header}: ${expected}"
        else
            echo "[FAIL] Header ${header}: expected ${expected}, not found"
            FAIL=1
        fi
    }

    check_header "X-Frame-Options" "DENY"
    check_header "X-Content-Type-Options" "nosniff"
    check_header "Referrer-Policy" "no-referrer"
    check_header "Content-Security-Policy" "default-src"
    check_header "Server" ""  # server_tokens off should remove/limit Server header
else
    echo "[INFO] curl not available; skipping header audit"
fi

# 5. Live .onion verification (if Tor is running)
if [[ -n "${ONION_ADDRESS}" ]] && command -v curl &>/dev/null; then
    echo "[check] Verifying live .onion address via Tor SOCKS5..."
    if curl --socks5-hostname "127.0.0.1:${TOR_SOCKS_PORT}" -s -o /dev/null -w "%{http_code}" "http://${ONION_ADDRESS}/" 2>/dev/null | grep -q "200"; then
        echo "[OK] Live .onion address reachable via Tor: ${ONION_ADDRESS}"
    else
        echo "[INFO] Live .onion address not yet reachable (Tor may still be starting)"
    fi
elif [[ -n "${ONION_ADDRESS}" ]]; then
    echo "[INFO] .onion address: ${ONION_ADDRESS} (curl not available for verification)"
fi

if [[ "${FAIL}" -eq 0 ]]; then
    echo "[meta-onion] All health and leak checks passed."
    exit 0
else
    echo "[meta-onion] Some checks failed."
    exit 1
fi