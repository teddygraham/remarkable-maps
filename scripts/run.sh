#!/usr/bin/env bash
# Run remarkable-maps on the device (stops xochitl first)
set -euo pipefail

DEVICE_IP="${RM_IP:-10.11.99.1}"
DEVICE_USER="${RM_USER:-root}"
INSTALL_DIR="/opt/remarkable-maps"

echo "=== Stopping xochitl ==="
ssh "${DEVICE_USER}@${DEVICE_IP}" "systemctl stop xochitl"

echo "=== Running remarkable-maps ==="
# Run with e-paper backend; trap to restart xochitl on exit
ssh "${DEVICE_USER}@${DEVICE_IP}" "
    trap 'systemctl start xochitl' EXIT
    cd ${INSTALL_DIR}
    QT_QUICK_BACKEND=epaper ./remarkable-maps -platform epaper
"
