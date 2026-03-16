# Remarkable Maps

A Qt Quick maps application for reMarkable Paper Tablets with online/offline tile support.

## Project Overview
- **Target**: reMarkable 2 (rm2), OS version 3.25.11
- **Framework**: Qt 5 + Qt Quick (QML) with e-paper backend
- **Language**: C++17 backend, QML frontend
- **Build**: CMake cross-compilation using reMarkable SDK

## Architecture
```
src/           C++ backend (tile cache, bookmarks, coordinate math)
qml/           QML frontend (map view, controls, panels)
scripts/       Device deployment and utility scripts
```

### Key classes
- `TileCache` — manages tile download, disk cache, offline region downloads
- `MapMath` — coordinate conversions (lon/lat <-> tile x/y)
- `BookmarkModel` — QAbstractListModel for saved locations
- `MapView.qml` — slippy map with touch pan, tile grid rendering

## Build & Deploy

### Prerequisites
1. Device OS version: **3.25.11**
2. reMarkable 2 SDK v3.25.1.1:
   `wget -4 https://storage.googleapis.com/remarkable-codex-toolchain/3.25.1.1/rm2/remarkable-production-image-5.5.125-rm2-public-x86_64-toolchain.sh`
   `chmod +x remarkable-production-image-5.5.125-rm2-public-x86_64-toolchain.sh && ./remarkable-production-image-5.5.125-rm2-public-x86_64-toolchain.sh`
3. Source SDK environment: `source /opt/codex/rm11x/3.25.1.1/environment-setup-cortexa7hf-neon-remarkable-linux-gnueabi`
4. Device in developer mode with SSH enabled

### Build
```bash
cmake . -B build
cmake --build build -j$(nproc)
```

### Deploy to device

**Split setup**: Build happens on a remote VM; the rM2 is on the user's local network.

```bash
# ON THE VM — build only:
cmake . -B build && cmake --build build -j$(nproc)

# Transfer build/remarkable-maps to your local machine (scp, rsync, etc.)

# ON YOUR LOCAL MACHINE — deploy to rM2:
./scripts/deploy-local.sh ./remarkable-maps <rm2-wifi-ip>
# Or via USB:
./scripts/deploy-local.sh ./remarkable-maps 10.11.99.1
```

### Run on device (from local machine)
```bash
ssh root@<rm2-ip> 'systemctl stop xochitl; cd /opt/remarkable-maps && QT_QUICK_BACKEND=epaper ./remarkable-maps -platform epaper; systemctl start xochitl'
```

## Development Conventions

### QML
- Use Qt 5.15 imports (`import QtQuick 2.15`)
- Prefer discrete UI updates over continuous animation (e-paper refresh is slow)
- High contrast: use #333333 on #ffffff, avoid light grays below #999999
- Touch targets minimum 48x48px (finger-friendly on e-paper)
- Avoid smooth animations — use property changes with no transitions

### C++
- Use `Q_INVOKABLE` to expose methods to QML, `Q_PROPERTY` for bindable state
- Network requests go through `QNetworkAccessManager` with User-Agent header
- All disk I/O under `~/.remarkable-maps/`
- Respect OSM tile usage policy: cache tiles, limit concurrent requests to 4

### E-Paper Considerations
- The display has high latency (~200ms full refresh, faster for partial)
- Minimize full-screen redraws — update only changed regions when possible
- Grayscale only (no color on rM1/rM2, limited on Paper Pro)
- Discrete zoom levels (no pinch-zoom animation)
- Pan by drag-and-release (shift tiles as block, then reload)

### Tile Server
- Source: `https://tile.openstreetmap.org/{z}/{x}/{y}.png`
- Must include User-Agent header
- Cache to `~/.remarkable-maps/cache/{z}/{x}/{y}.png`
- Max 4 concurrent downloads
- Tile size: 256x256 PNG

## Testing
- No device required for QML logic testing — use `qmlscene` on host
- C++ unit tests with Qt Test framework
- Integration testing requires physical device or QEMU ARM emulation
