#!/usr/bin/env bash
# Rendu natif distant uniquement : écran virtuel, pilote audio Dummy, film sans piste audio.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
command -v xvfb-run >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
capture_dir="build/captures/projection_lance"
if [ "${1:-}" = "--cercle" ]; then capture_dir="build/captures/cercle_lance"; fi
if [ "${1:-}" = "--garde" ]; then capture_dir="build/captures/garde_lointaine"; fi
mkdir -p "$capture_dir"
xvfb-run -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 4 --write-movie build/projection-lance-format.avi -s tools/capture/capture_projection_lance.gd -- --fenetre \
  > build/projection-lance-format.log 2>&1
capture_size="$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 build/projection-lance-format.avi)"
[ "$capture_size" = "1280x720" ] || { echo "Cadre incorrect : $capture_size" >&2; exit 1; }
xvfb-run -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 600 --write-movie build/projection-lance.avi -s tools/capture/capture_projection_lance.gd -- "${@:1}" \
  > build/projection-lance.log 2>&1
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/projection-lance.log; then
  cat build/projection-lance.log; exit 1
fi
ffmpeg -y -i build/projection-lance.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p \
  -movflags +faststart "$capture_dir/projection.mp4"
python3 tools/capture/check_projection_lance.py "${@:1}"
