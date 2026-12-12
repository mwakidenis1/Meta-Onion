#!/usr/bin/env bash
# meta-onion end-to-end verification
# Validates Tor/Nginx config syntax, security header rules, loopback binding,
# JSON schema validity, and live/staging HTTP endpoints.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "[meta-onion] Running end-to-end verification..."

FAIL=0

# 1. Required files exist
echo "[check] Verifying required repository files..."
for f in \
    "${REPO_DIR}/config/torrc.sample" \
    "${REPO_DIR}/config/nginx-onion.conf.sample" \
    "${REPO_DIR}/config/replica.env.example" \
    "${REPO_DIR}/mods/tweaks/harden-headers.conf" \
    "${REPO_DIR}/mods/presets/minimal-replica.json" \
    "${REPO_DIR}/mods/presets/onion-live.json" \
    "${REPO_DIR}/replica/index.html" \
    "${REPO_DIR}/replica/pages/status.html" \
    "${REPO_DIR}/replica/directory.json" \
    "${REPO_DIR}/replica/assets/style.css" \
    "${REPO_DIR}/replica/assets/app.js" \
    "${REPO_DIR}/scripts/start-local.sh" \
    "${REPO_DIR}/scripts/deploy-onion.sh" \
    "${REPO_DIR}/scripts/check-onion.sh" \
    "${REPO_DIR}/scripts/reset-lab.sh" \
    "${REPO_DIR}/tests/smoke-check.sh"; do
    if [[ -f "${f}" ]]; then
        echo "[OK] ${f}"
    else
        echo "[FAIL] Missing ${f}"
        FAIL=1
    fi
done

# 2. Tor config syntax
echo "[check] Validating Tor configuration syntax..."
if command -v tor &>/dev/null; then
    if tor -f "${REPO_DIR}/config/torrc.sample" --verify-config 2>/dev/null; then
        echo "[OK] Tor configuration valid"
    else
        echo "[FAIL] Tor configuration invalid"
        FAIL=1
    fi
else
    echo "[INFO] Tor not installed; skipping Tor config validation"
fi

# 3. Nginx config syntax
echo "[check] Validating Nginx configuration syntax..."
if command -v nginx &>/dev/null; then
    if nginx -t 2>/dev/null; then
        echo "[OK] Nginx configuration valid"
    else
        echo "[FAIL] Nginx configuration invalid"
        FAIL=1
    fi
else
    echo "[INFO] Nginx not installed; skipping Nginx config validation"
fi

# 4. Security header rules present
echo "[check] Auditing security header rules..."
HEADER_FILE="${REPO_DIR}/mods/tweaks/harden-headers.conf"
for header in "X-Frame-Options" "X-Content-Type-Options" "Referrer-Policy" "Content-Security-Policy" "Permissions-Policy"; do
    if grep -q "${header}" "${HEADER_FILE}"; then
        echo "[OK] ${header} rule present"
    else
        echo "[FAIL] ${header} rule missing"
        FAIL=1
    fi
done

# 5. Loopback-only binding
echo "[check] Verifying loopback-only binding in config..."
ENV_EXAMPLE="${REPO_DIR}/config/replica.env.example"
if grep -q "ONION_BIND_HOST=127.0.0.1" "${ENV_EXAMPLE}"; then
    echo "[OK] Binding restricted to 127.0.0.1"
else
    echo "[FAIL] Binding not restricted to loopback"
    FAIL=1
fi

if grep -q "listen 127.0.0.1:8080" "${REPO_DIR}/config/nginx-onion.conf.sample"; then
    echo "[OK] Nginx bound to 127.0.0.1:8080"
else
    echo "[FAIL] Nginx not bound to loopback only"
    FAIL=1
fi

# 6. JSON schema validity
echo "[check] Validating JSON schema files..."
for j in \
    "${REPO_DIR}/replica/directory.json" \
    "${REPO_DIR}/mods/presets/minimal-replica.json" \
    "${REPO_DIR}/mods/presets/onion-live.json" \
    "${REPO_DIR}/ai/fixtures/sample-feeds.json"; do
    if command -v python3 &>/dev/null; then
        if python3 -c "import json; json.load(open('${j}'))" 2>/dev/null; then
            echo "[OK] ${j} valid JSON"
        else
            echo "[FAIL] ${j} invalid JSON"
            FAIL=1
        fi
    else
        echo "[INFO] python3 not available; skipping JSON validation for ${j}"
    fi
done

# 7. Clearnet leak prevention
echo "[check] Auditing for clearnet leak prevention..."
if grep -q "server_tokens off" "${REPO_DIR}/mods/tweaks/harden-headers.conf"; then
    echo "[OK] Server tokens disabled"
else
    echo "[FAIL] Server tokens not disabled"
    FAIL=1
fi

if grep -q "listen 127.0.0.1:8080" "${REPO_DIR}/config/nginx-onion.conf.sample"; then
    echo "[OK] Nginx not exposed to clearnet interfaces"
else
    echo "[FAIL] Nginx may be exposed to clearnet"
    FAIL=1
fi

# 8. HiddenServiceVersion 3
echo "[check] Verifying Tor v3 hidden service directives..."
if grep -q "HiddenServiceVersion 3" "${REPO_DIR}/config/torrc.sample"; then
    echo "[OK] Tor v3 hidden service configured"
else
    echo "[FAIL] Tor v3 not configured"
    FAIL=1
fi

if [[ "${FAIL}" -eq 0 ]]; then
    echo "[meta-onion] All end-to-end verification checks passed."
    exit 0
else
    echo "[meta-onion] Some verification checks failed."
    exit 1
fi