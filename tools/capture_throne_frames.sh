#!/usr/bin/env bash
# Huit protocoles de diagnostic, pas une validation artistique ; un code moteur zéro seul ne valide pas la capture.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
OUT=build/captures/diagnostic_trone
mkdir -p "$OUT"
for name in roi_continu roi_pause_1 roi_pause_2 roi_pause_squelettes roi_continu_sans_flou roi_recit_pause roi_recit_pause_2 roi_recit_pause_squelettes; do
  rm -f "$OUT/$name.png"
done
# Trois historiques prennent plus de 20 s simulées ; 1 200 images à 30 Hz gardent
# une borne de 40 s sans tronquer le huitième protocole avant sa dernière réplique.
"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --quit-after 1200 \
  -s tools/capture/capture_throne_frames.gd 2>&1 | tee "$OUT/moteur.log"
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' "$OUT/moteur.log"; then
  exit 1
fi
grep -q 'TRONE NATIF : huit protocoles produits' "$OUT/moteur.log"
for name in roi_continu roi_pause_1 roi_pause_2 roi_pause_squelettes roi_continu_sans_flou roi_recit_pause roi_recit_pause_2 roi_recit_pause_squelettes; do
  test -s "$OUT/$name.png"
done
