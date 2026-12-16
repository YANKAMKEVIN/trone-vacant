#!/usr/bin/env bash
# Preuves de l'estoc : gros plans (mains, pieds, pagne) aux instants clés et vidéo avant/après.
# Usage : tools/animation/kame_estoc/preuves.sh <glb_avant> <python_avec_pillow>
set -euo pipefail
cd "$(dirname "$0")/../../.."
AVANT="$1"; PY="${2:-python3}"
ICI=tools/animation/kame_estoc
B="$PWD/build/kame_estoc/gros_plans"
ART="$PWD/art/animation/kame_lance"
rm -rf "$B"
blender -b --factory-startup -noaudio -P $ICI/gros_plans.py -- kame_lance_estoc "$B" 0 0.33 0.5 0.6 1.0 >/dev/null
for s in main_D main_G pieds pagne; do
	lignes=()
	for t in 0.00:garde 0.33:préparation 0.50:propulsion 0.60:contact 1.00:récupération; do
		k=${t%%:*}
		lignes+=("${t#*:}=$B/${s}_${k}_face.png,$B/${s}_${k}_profil.png,$B/${s}_${k}_trois_quarts.png")
	done
	(cd tools/animation/kame_lance && "$PY" planche.py "$ART/gros_plans_estoc_$s.png" \
		"kame_lance_estoc — gros plans $s (face, profil, trois quarts)" "${lignes[@]}")
done
$ICI/video_avant_apres.sh "$AVANT" assets/personnages/kame/kame_lance.glb "$ART/kame_estoc_avant_apres.mp4" "$PY"
