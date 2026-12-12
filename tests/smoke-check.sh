#!/usr/bin/env bash
# meta-onion smoke checks
# Lightweight verification of local services and expected routes.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "[meta-onion] Running smoke checks..."

FAIL=0

# Check required files exist
for f in \
    "${REPO_DIR}/replica/index.html" \
    "${REPO_DIR}/replica/pages/status.html" \
    "${REPO_DIR}/replica/directory.json" \
    "${REPO_DIR}/config/replica.env.example" \
    "${REPO_DIR}/config/torrc.sample" \
    "${REPO_DIR}/config/nginx-onion.conf.sample"; do
    if [[ -f "${f}" ]]; then
        echo "[OK] ${f}"
    else
        echo "[FAIL] Missing ${f}"
        FAIL=1
    fi
done

# Check scripts are executable-ish (exist)
for s in \
    "${REPO_DIR}/scripts/start-local.sh" \
    "${REPO_DIR}/scripts/check-onion.sh" \
    "${REPO_DIR}/scripts/reset-lab.sh"; do
    if [[ -f "${s}" ]]; then
        echo "[OK] ${s}"
    else
        echo "[FAIL] Missing ${s}"
        FAIL=1
    fi
done

if [[ "${FAIL}" -eq 0 ]]; then
    echo "[meta-onion] Smoke checks passed."
    exit 0
else
    echo "[meta-onion] Smoke checks failed."
    exit 1
fi