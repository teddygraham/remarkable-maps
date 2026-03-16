#!/usr/bin/env bash
# Deploy remarkable-maps to rM2 from a LOCAL machine.
# Use this when the build happens on a remote VM.
#
# Usage: ./deploy-local.sh <path-to-binary> [device-ip]
#
# Example:
#   ./deploy-local.sh ./remarkable-maps 192.168.1.42
#   ./deploy-local.sh ./remarkable-maps 10.11.99.1   # USB
set -euo pipefail

BINARY="${1:?Usage: deploy-local.sh <path-to-binary> [device-ip]}"
DEVICE_IP="${2:-10.11.99.1}"
DEVICE_USER="${RM_USER:-root}"
INSTALL_DIR="/opt/remarkable-maps"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Deploying to ${DEVICE_IP} ==="
ssh "${DEVICE_USER}@${DEVICE_IP}" "mkdir -p ${INSTALL_DIR}/qml"
scp "${BINARY}" "${DEVICE_USER}@${DEVICE_IP}:${INSTALL_DIR}/remarkable-maps"
scp "${SCRIPT_DIR}/../qml/"*.qml "${DEVICE_USER}@${DEVICE_IP}:${INSTALL_DIR}/qml/"

echo "=== Deployed. Run with: ==="
echo "ssh ${DEVICE_USER}@${DEVICE_IP} 'systemctl stop xochitl; cd ${INSTALL_DIR} && QT_QUICK_BACKEND=epaper ./remarkable-maps -platform epaper; systemctl start xochitl'"
