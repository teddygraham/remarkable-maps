#!/usr/bin/env bash
# Capture a screenshot from the reMarkable device framebuffer
set -euo pipefail

DEVICE_IP="${RM_IP:-10.11.99.1}"
DEVICE_USER="${RM_USER:-root}"
OUTPUT="${1:-screenshot_$(date +%Y%m%d_%H%M%S).png}"

echo "=== Capturing framebuffer ==="
ssh "${DEVICE_USER}@${DEVICE_IP}" "cat /dev/fb0" > /tmp/rm_fb.raw

# reMarkable 2: 1404x1872 16-bit grayscale
WIDTH=1404
HEIGHT=1872

if command -v convert &> /dev/null; then
    convert -depth 16 -size "${WIDTH}x${HEIGHT}" gray:/tmp/rm_fb.raw "${OUTPUT}"
    echo "=== Screenshot saved to ${OUTPUT} ==="
elif command -v ffmpeg &> /dev/null; then
    ffmpeg -y -f rawvideo -pixel_format gray16le -video_size "${WIDTH}x${HEIGHT}" \
        -i /tmp/rm_fb.raw "${OUTPUT}" 2>/dev/null
    echo "=== Screenshot saved to ${OUTPUT} ==="
else
    echo "Install ImageMagick or ffmpeg to convert framebuffer to PNG"
    echo "Raw framebuffer saved to /tmp/rm_fb.raw"
fi

rm -f /tmp/rm_fb.raw
