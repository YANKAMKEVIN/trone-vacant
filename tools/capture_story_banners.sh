#!/usr/bin/env bash
# Quatre vraies images obligatoires ; un code moteur zéro seul ne valide pas la capture.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Xvfb requis : aucune fenêtre locale." >&2; exit 2; }
OUT=build/captures/reference_2d/bandeaux
mkdir -p "$OUT"
for name in consigne_fr consigne_en consigne_etroite objectif_etroit; do
  rm -f "$OUT/$name.png"
done
"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --fixed-fps 30 --quit-after 300 \
  -s tools/capture/capture_story_banners.gd 2>&1 | tee "$OUT/moteur.log"
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' "$OUT/moteur.log"; then
  exit 1
fi
grep -q 'BANDEAUX NATIFS : quatre vues cadrées' "$OUT/moteur.log"
for name in consigne_fr consigne_en consigne_etroite objectif_etroit; do
  test -s "$OUT/$name.png"
done
