#!/usr/bin/env bash
# Build and deploy remarkable-maps to a reMarkable tablet via SSH
set -euo pipefail

DEVICE_IP="${RM_IP:-10.11.99.1}"
DEVICE_USER="${RM_USER:-root}"
INSTALL_DIR="/opt/remarkable-maps"

# Source SDK if not already sourced
if [ -z "${CC:-}" ]; then
    SDK_ENV="/opt/codex/rm11x/3.25.1.1/environment-setup-cortexa7hf-neon-remarkable-linux-gnueabi"
    if [ -f "$SDK_ENV" ]; then
        echo "=== Sourcing reMarkable 2 SDK ==="
        source "$SDK_ENV"
    else
        echo "ERROR: SDK not found at $SDK_ENV"
        echo "Download: https://storage.googleapis.com/remarkable-codex-toolchain/3.25.1.1/rm2/remarkable-production-image-5.5.125-rm2-public-x86_64-toolchain.sh"
        exit 1
    fi
fi

echo "=== Building remarkable-maps ==="
cmake . -B build
cmake --build build -j$(nproc)

echo "=== Deploying to ${DEVICE_IP} ==="
ssh "${DEVICE_USER}@${DEVICE_IP}" "mkdir -p ${INSTALL_DIR}/qml"
scp build/remarkable-maps "${DEVICE_USER}@${DEVICE_IP}:${INSTALL_DIR}/"
scp qml/*.qml "${DEVICE_USER}@${DEVICE_IP}:${INSTALL_DIR}/qml/"

echo "=== Deployed to ${INSTALL_DIR} ==="
echo "Run with: ssh ${DEVICE_USER}@${DEVICE_IP} '${INSTALL_DIR}/run.sh'"
