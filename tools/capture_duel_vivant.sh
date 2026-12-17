#!/usr/bin/env bash
# Duel complet natif : uniquement sur écran virtuel, aucun son ni piste audio.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
mkdir -p build/captures/duel_vivant
if [ "${1:-}" = "--apercu-cour" ]; then
  "$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
    --quit-after 150 -s tools/capture/capture_duel_vivant.gd -- --apercu-cour \
    > build/cour-apercu.log 2>&1
  if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/cour-apercu.log; then
    cat build/cour-apercu.log; exit 1
  fi
  python3 -c 'import sys; from pathlib import Path; sys.path.insert(0,"tools/capture"); from check_lance_originale import check_image; [check_image(Path("build/captures/duel_vivant") / (n + ".png")) for n in ["cour_menu", "cour_menu_suite"]]'
  exit 0
fi
# Trois images de précontrôle suffisent à détecter un encodage recadré avant le long rendu.
"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 4 --write-movie build/duel-format.avi -s tools/capture/capture_duel_vivant.gd -- --fenetre \
  > build/duel-format.log 2>&1
capture_size="$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 build/duel-format.avi)"
[ "$capture_size" = "1280x720" ] || { cat build/duel-format.log; echo "Cadre vidéo incorrect : $capture_size" >&2; exit 1; }
"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --resolution 1280x720 \
  --quit-after 1500 --write-movie build/duel-vivant.avi -s tools/capture/capture_duel_vivant.gd \
  2>&1 | tee build/duel-vivant.log
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/duel-vivant.log; then
  exit 1
fi
ffmpeg -y -i build/duel-vivant.avi -an -c:v libx264 -crf 20 -pix_fmt yuv420p \
  -movflags +faststart build/captures/duel_vivant/duel.mp4
python3 tools/capture/check_duel_vivant.py
