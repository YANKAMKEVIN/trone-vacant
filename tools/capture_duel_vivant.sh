#!/usr/bin/env bash
# Duel complet natif : uniquement sur écran virtuel, aucun son ni piste audio.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
mkdir -p build/captures/duel_vivant
"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 1500 --write-movie build/duel-vivant.avi -s tools/capture/capture_duel_vivant.gd \
  2>&1 | tee build/duel-vivant.log
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/duel-vivant.log; then
  exit 1
fi
ffmpeg -y -i build/duel-vivant.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p \
  -movflags +faststart build/captures/duel_vivant/duel.mp4
python3 tools/capture/check_duel_vivant.py
