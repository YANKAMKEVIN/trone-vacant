#!/usr/bin/env bash
# Rendu natif distant uniquement : écran virtuel, pilote audio Dummy, film sans piste audio.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
command -v xvfb-run >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
mkdir -p build/captures/signature_percee
xvfb-run -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 4 --write-movie build/signature-format.avi -s tools/capture/capture_signature_percee.gd -- --fenetre \
  > build/signature-format.log 2>&1
capture_size="$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 build/signature-format.avi)"
[ "$capture_size" = "1280x720" ] || { echo "Cadre incorrect : $capture_size" >&2; exit 1; }
xvfb-run -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 1800 --write-movie build/signature-percee.avi -s tools/capture/capture_signature_percee.gd \
  > build/signature-percee.log 2>&1
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/signature-percee.log; then
  cat build/signature-percee.log; exit 1
fi
ffmpeg -y -i build/signature-percee.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p \
  -movflags +faststart build/captures/signature_percee/signature.mp4
python3 tools/capture/check_signature_percee.py
