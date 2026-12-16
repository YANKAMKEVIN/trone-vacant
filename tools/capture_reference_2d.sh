#!/usr/bin/env bash
# Rendu natif uniquement sous écran virtuel ; aucun lancement dans une fenêtre locale.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Un écran virtuel Xvfb est requis." >&2; exit 2; }
mkdir -p build/captures/reference_2d
"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 6000 --write-movie build/reference-2d.avi \
  -s tools/capture/capture_reference_2d.gd 2>&1 | tee build/reference-2d.log
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/reference-2d.log; then
  exit 1
fi
ffmpeg -y -i build/reference-2d.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p \
  -movflags +faststart build/captures/reference_2d/comparatif.mp4
python3 tools/capture/check_reference_2d.py --images
