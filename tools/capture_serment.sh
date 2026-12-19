#!/usr/bin/env bash
# Rendu natif distant uniquement : écran virtuel, pilote audio Dummy, film sans piste audio.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
command -v xvfb-run >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
mkdir -p build/captures/serment_du_ciel
xvfb-run -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 4 --write-movie build/serment-format.avi -s tools/capture/capture_serment.gd -- --fenetre \
  > build/serment-format.log 2>&1
capture_size="$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 build/serment-format.avi)"
[ "$capture_size" = "1280x720" ] || { echo "Cadre incorrect : $capture_size" >&2; exit 1; }
xvfb-run -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 900 --write-movie build/serment-du-ciel.avi -s tools/capture/capture_serment.gd \
  > build/serment-du-ciel.log 2>&1
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/serment-du-ciel.log; then
  cat build/serment-du-ciel.log; exit 1
fi
ffmpeg -y -i build/serment-du-ciel.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p \
  -movflags +faststart build/captures/serment_du_ciel/serment.mp4
python3 tools/capture/check_serment.py
