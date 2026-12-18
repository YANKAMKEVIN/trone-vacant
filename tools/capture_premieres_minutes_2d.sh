#!/usr/bin/env bash
# Premières minutes du prologue 2D : images natives comparables avant/après (Xvfb, sans son ;
# jamais de fenêtre locale). Même liste à chaque lot : les noms servent à comparer.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Un écran virtuel Xvfb est requis." >&2; exit 2; }
OUT=build/captures/premieres_minutes
mkdir -p "$OUT"
: > build/premieres_minutes.log
shot() {  # nom, puis les arguments de tools/capture/capture_2d.gd
	local name="$1"; shift
	"$XVFB" -a "$GODOT" --audio-driver Dummy --path . --resolution 2340x1080 \
		-s tools/capture/capture_2d.gd -- "$@" "--sortie=res://$OUT/$name.png" 2>&1 | tee -a build/premieres_minutes.log
}
shot 01_appartements_exploration --depart=prologue --sans-recit
shot 02_appartements_dialogue --depart=prologue
shot 03_grande_cour --depart=prologue --lieu=grande_cour --sans-recit
shot 04_salle_du_trone --depart=prologue --lieu=salle_du_trone --sans-recit
shot 05_couloir_servantes --depart=prologue --lieu=couloir_servantes --sans-recit
shot 06_jardins_exploration --depart=prologue --lieu=jardins_fleuve --sans-recit
shot 06b_jardins_alerte --depart=prologue --lieu=jardins_fleuve --sans-recit --alerte=soldats_porte
shot 07_jardins_combat --depart=prologue --lieu=jardins_fleuve --combat=soldats_porte
shot 08_foret_exploration --depart=prologue --lieu=foret_fleuve --sans-recit
shot 08b_foret_regard --depart=prologue --lieu=foret_fleuve --heros=300,880 --sans-recit
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' build/premieres_minutes.log; then
	exit 1
fi
test "$(ls "$OUT"/*.png | wc -l)" -eq 10
