---
description: Run remarkable-maps on a connected device (stops xochitl, restarts on exit). Usage: /run [device-ip]
---

Run the deployed remarkable-maps application on the reMarkable device.

Device IP defaults to 10.11.99.1 (USB). Pass an IP as argument for WiFi.

Steps:
1. Verify SSH connectivity
2. Check that /opt/remarkable-maps/remarkable-maps exists on device
3. Stop xochitl: `ssh root@{IP} systemctl stop xochitl`
4. Run the app: `ssh root@{IP} 'cd /opt/remarkable-maps && QT_QUICK_BACKEND=epaper ./remarkable-maps -platform epaper'`
5. When the app exits (or user cancels), restart xochitl: `ssh root@{IP} systemctl start xochitl`

IMPORTANT: Always restart xochitl, even if the app crashes. The device is unusable without it.
