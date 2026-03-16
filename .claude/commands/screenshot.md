---
description: Capture a screenshot from the reMarkable device framebuffer. Usage: /screenshot [output-filename]
---

Capture the current framebuffer from the connected reMarkable device and save it as a PNG.

Steps:
1. Verify SSH connectivity to device (default 10.11.99.1)
2. Run the screenshot script: `./scripts/screenshot.sh {output-filename}`
3. If ImageMagick/ffmpeg not available, suggest installing one
4. Display the resulting image path so it can be viewed
