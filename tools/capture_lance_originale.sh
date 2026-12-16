#!/usr/bin/env bash
# Clips Blender dans la cour 3D : uniquement sur écran virtuel, film sans piste audio.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
mkdir -p build/captures/lance_originaux
"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1170x540 --quit-after 1800 \
  --write-movie build/lance-originaux.avi -s tools/capture/capture_mouvements.gd -- \
  --film --enfant --cour --originaux --techniques=frapper_lance,percee,balayage \
  2>&1 | tee build/lance-originaux.log
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/lance-originaux.log; then
  exit 1
fi
ffmpeg -y -i build/lance-originaux.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p \
  -movflags +faststart build/captures/lance_originaux/comparatif.mp4
python3 tools/capture/check_lance_originale.py
