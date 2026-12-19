#!/usr/bin/env bash
# Rendu natif distant uniquement : écran virtuel, pilote audio Dummy, film sans piste audio.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
command -v xvfb-run >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
capture_dir="build/captures/duel_adulte"
if [ "${1:-}" = "--sabre" ]; then capture_dir="build/captures/duel_sabre"; fi
if [ "${1:-}" = "--masse" ]; then capture_dir="build/captures/duel_masse"; fi
mkdir -p "$capture_dir"
xvfb-run -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 4 --write-movie build/duel-adulte-format.avi -s tools/capture/capture_duel_adulte.gd -- --fenetre \
  > build/duel-adulte-format.log 2>&1
capture_size="$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 build/duel-adulte-format.avi)"
[ "$capture_size" = "1280x720" ] || { echo "Cadre incorrect : $capture_size" >&2; exit 1; }
xvfb-run -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 2400 --write-movie build/duel-adulte.avi -s tools/capture/capture_duel_adulte.gd -- "${@:1}" \
  > build/duel-adulte.log 2>&1
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/duel-adulte.log; then
  cat build/duel-adulte.log; exit 1
fi
ffmpeg -y -i build/duel-adulte.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p \
  -movflags +faststart "$capture_dir/duel.mp4"
python3 tools/capture/check_duel_adulte.py "${@:1}"
