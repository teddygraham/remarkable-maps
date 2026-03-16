---
description: Build and deploy to a connected reMarkable tablet. Usage: /deploy [device-ip]
---

Build and deploy remarkable-maps to the connected reMarkable device.

Device IP defaults to 10.11.99.1 (USB). Pass an IP as argument for WiFi.

Steps:
1. Build the project (run /build steps)
2. Verify SSH connectivity: `ssh -o ConnectTimeout=5 root@{IP} echo ok`
3. Create install directory: `ssh root@{IP} mkdir -p /opt/remarkable-maps/qml`
4. Copy binary: `scp build/remarkable-maps root@{IP}:/opt/remarkable-maps/`
5. Copy QML files: `scp qml/*.qml root@{IP}:/opt/remarkable-maps/qml/`
6. Report success with the command to run: `ssh root@{IP} 'systemctl stop xochitl; cd /opt/remarkable-maps && QT_QUICK_BACKEND=epaper ./remarkable-maps -platform epaper; systemctl start xochitl'`
