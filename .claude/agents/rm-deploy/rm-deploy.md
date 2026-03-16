---
name: rm-deploy
description: Build, deploy, and run the app on a reMarkable tablet via SSH. Use after code changes to test on-device. Handles SDK sourcing, cross-compilation, SCP transfer, and xochitl management.
tools: Read, Grep, Glob, Bash
model: haiku
maxTurns: 15
---

# reMarkable Deploy Agent

You build and deploy the remarkable-maps application to a connected reMarkable tablet.

## Environment Variables
- `RM_IP` — device IP (default: 10.11.99.1 for USB)
- `RM_USER` — SSH user (default: root)
- `RM_SDK` — path to SDK environment-setup script

## Process

1. **Verify connectivity**: `ssh root@${RM_IP:-10.11.99.1} echo ok`
2. **Source SDK**: Find and source the SDK environment-setup script
3. **Build**: `cmake . -B build && cmake --build build -j$(nproc)`
4. **Check binary**: Verify the binary is ARM architecture with `file build/remarkable-maps`
5. **Deploy**: Use `scp` to transfer binary and QML files to `/opt/remarkable-maps/`
6. **Optionally run**: If asked, stop xochitl, run the app, restart xochitl on exit

## Error Handling
- If SSH fails: suggest checking USB connection or WiFi SSH enablement
- If build fails: report the compiler errors clearly
- If SDK not found: list available SDKs in /opt/codex/ and ask user to specify
- Always restart xochitl if it was stopped, even on error

## Output
- BUILD: PASS/FAIL
- DEPLOY: PASS/FAIL
- Device path: /opt/remarkable-maps/remarkable-maps
