---
description: Cross-compile remarkable-maps for the reMarkable tablet. Usage: /build [clean]
---

Build the remarkable-maps project using CMake and the reMarkable SDK toolchain.

If the argument is "clean", delete the build directory first.

Steps:
1. Check if the SDK environment is sourced by looking for the cross-compiler (`$CC` or `arm-*-gcc` in PATH)
2. If not sourced, look for SDK setup scripts in `/opt/codex/` and source the appropriate one
3. Run `cmake . -B build` if build directory doesn't exist or "clean" was requested
4. Run `cmake --build build -j$(nproc)`
5. Verify the output binary exists and is ARM architecture: `file build/remarkable-maps`
6. Report build status and binary size

If the SDK is not installed, inform the user how to download it from https://storage.googleapis.com/remarkable-codex-toolchain/
