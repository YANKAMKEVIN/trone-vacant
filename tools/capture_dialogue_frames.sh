#!/usr/bin/env bash
# Neuf vraies images obligatoires ; un code moteur zéro seul ne valide pas la capture.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
OUT=build/captures/dialogue_frames
mkdir -p "$OUT"
for name in sekou_rapproche sekou_gros_plan sekou_epaule tidiane_rapproche tidiane_gros_plan tidiane_epaule tidiane_adulte_rapproche tidiane_adulte_gros_plan tidiane_adulte_epaule; do
  rm -f "$OUT/$name.png"
done
"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --quit-after 600 \
  -s tools/capture/capture_dialogue_frames.gd 2>&1 | tee "$OUT/moteur.log"
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' "$OUT/moteur.log"; then
  exit 1
fi
grep -q 'CADRAGES NATIFS : neuf visages contrôlés' "$OUT/moteur.log"
for name in sekou_rapproche sekou_gros_plan sekou_epaule tidiane_rapproche tidiane_gros_plan tidiane_epaule tidiane_adulte_rapproche tidiane_adulte_gros_plan tidiane_adulte_epaule; do
  test -s "$OUT/$name.png"
done
