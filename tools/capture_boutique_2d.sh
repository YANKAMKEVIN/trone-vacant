#!/usr/bin/env bash
# Captures de la fiche Play Store du Trône vacant 2D : le vrai jeu, paysage 1920×1080, FR puis EN
# (Xvfb, sans son, jamais de fenêtre locale). Sortie : build/captures/boutique/<fr|en>/<nom>.png
# puis JPEG q88 < 400 Ko dans docs/boutique/captures/<fr|en>/ (tools/boutique_jpeg.py).
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Un écran virtuel Xvfb est requis." >&2; exit 2; }
LOG=build/boutique.log
mkdir -p build/captures/boutique
: > "$LOG"
CAMP=(--depart=chapitre12_camp)
shot() {  # langue, nom, puis les arguments de tools/capture/capture_2d.gd
	local lang="$1" name="$2"; shift 2
	local out="build/captures/boutique/$lang"
	mkdir -p "$out"
	"$XVFB" -a -s "-screen 0 1920x1080x24" "$GODOT" --audio-driver Dummy --path . --resolution 1920x1080 \
		-s tools/capture/capture_2d.gd -- "--langue=$lang" "$@" "--sortie=res://$out/$name.png" 2>&1 | tee -a "$LOG" || true
}
for lang in fr en; do
	shot "$lang" 01_exploration_jour --depart=prologue --lieu=bassin_source --sans-recit
	shot "$lang" 02_exploration_nuit --depart=prologue --lieu=jardins_fleuve --sans-recit
	shot "$lang" 03_discretion_regard --depart=prologue --lieu=foret_fleuve --heros=300,880 --sans-recit
	shot "$lang" 04_dialogue_buste --depart=prologue
	shot "$lang" 05_combat --depart=prologue --lieu=jardins_fleuve --combat=soldats_porte
	shot "$lang" 06_carte_voyage "${CAMP[@]}" --carte
	shot "$lang" 07_camp_aube "${CAMP[@]}" --sans-recit
	shot "$lang" 08_lieu_cercle_des_rois --depart=prologue --lieu=cercle_rois --sans-recit
done
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' "$LOG"; then
	echo "Erreurs de script dans $LOG" >&2
fi
ls build/captures/boutique/*/*.png | wc -l
