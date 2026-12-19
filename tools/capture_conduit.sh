#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
command -v xvfb-run >/dev/null || { echo 'Écran virtuel Xvfb requis.' >&2; exit 2; }
mkdir -p build/captures/conduit
xvfb-run -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 6000 --write-movie build/conduit.avi -s tools/capture/capture_conduit.gd \
  2>&1 | tee build/conduit.log
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/conduit.log; then exit 1; fi
ffmpeg -y -i build/conduit.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p -movflags +faststart build/captures/conduit/conduit.mp4
python3 tools/capture/check_conduit.py
