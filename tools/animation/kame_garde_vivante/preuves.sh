#!/usr/bin/env bash
# Rendus, film muet et planches de gros plans d'un clip, depuis le GLB candidat réimporté.
# Usage : preuves.sh <clip> <python_avec_pillow>
set -euo pipefail
cd "$(dirname "$0")/../../.."
CLIP="$1"; PY="${2:-python3}"
ICI=tools/animation/kame_garde_vivante
B=build/kame_garde_vivante
ART=art/animation/kame_garde_vivante
BL="blender -b --factory-startup --threads 2 -noaudio"
R="$B/rendus/$CLIP"
rm -rf "$R" "$B/images_$CLIP"
for mode in film buste avant plans; do
	$BL -P $ICI/rendre.py -- "$B/kame_gardes.glb" "$B/cuisson.json" "$R/$mode" "$CLIP" "$mode" >/dev/null
done
SOURCE="GLB candidat réimporté dans Blender (Workbench, sans effets), lance à l'attache du jeu"
case "$CLIP" in *avance*|*retrait*) SOURCE="$SOURCE ; trajet de démonstration ajouté à l'affichage (absent du GLB)";; esac
"$PY" $ICI/film.py "$R" "$B/images_$CLIP" "$CLIP" "$SOURCE"
mkdir -p "$ART/films" "$ART/planches"
ffmpeg -loglevel error -y -framerate 60 -i "$B/images_$CLIP/%05d.png" -c:v libx264 -crf 20 \
	-pix_fmt yuv420p -an "$ART/films/$CLIP.mp4"
for sujet in main_D main_G pieds; do
	lignes=()
	for u in 0.00 0.25 0.50 0.75; do
		lignes+=("phase $u=$R/plans/${sujet}_${u}_face.png,$R/plans/${sujet}_${u}_profil.png,$R/plans/${sujet}_${u}_trois_quarts.png")
	done
	"$PY" tools/animation/kame_lance/planche.py "$ART/planches/${CLIP}__${sujet}.png" \
		"$CLIP — $sujet — phases 0 / 0,25 / 0,5 / 0,75 du cycle (face, profil, trois quarts)" "${lignes[@]}"
done
echo "preuves : $ART/films/$CLIP.mp4, $ART/planches/${CLIP}__*.png"
