#!/usr/bin/env bash
# Jamais de fenêtre locale : l'absence de Xvfb interdit le lancement.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Un écran virtuel Xvfb est requis." >&2; exit 2; }
mkdir -p build/captures/duel_peint
"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 6000 --write-movie build/duel-peint.avi \
  -s tools/capture/capture_duel_peint.gd -- "$@" 2>&1 | tee build/duel-peint.log
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/duel-peint.log; then exit 1; fi
ffmpeg -y -i build/duel-peint.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p \
  -movflags +faststart build/captures/duel_peint/duel.mp4
python3 tools/capture/check_duel_peint.py
