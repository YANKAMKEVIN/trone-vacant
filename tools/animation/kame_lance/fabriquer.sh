#!/usr/bin/env bash
# Chaîne complète des animations de lance de Kamé enfant, en arrière-plan (sans fenêtre, sans son).
# Usage : tools/animation/kame_lance/fabriquer.sh [python_avec_pillow]
set -euo pipefail
cd "$(dirname "$0")/../../.."
PY="${1:-python3}"
ICI=tools/animation/kame_lance
B=build/kame_lance
ART=art/animation/kame_lance
BL="blender -b --factory-startup -noaudio"
mkdir -p "$B" "$ART/poses"
$BL -P $ICI/cuisson.py -- "$B" >/dev/null
$BL -P $ICI/export_glb.py -- "$B/cuisson.json" "$B/kame_lance.glb" >/dev/null
python3 $ICI/comparer_glb.py assets/personnages/kame/kame.glb "$B/kame_lance.glb"
godot --headless --path . -s $ICI/verifier_godot.gd -- "$PWD/$B/kame_lance.glb" \
	"$PWD/$B/verif_godot.json" >/dev/null 2>&1
python3 $ICI/manifeste.py "$B" "$ART/manifeste.json"
rm -rf "$B/images" "$B/poses"
$BL -P $ICI/video.py -- "$B/kame_lance.glb" "$B/images" >/dev/null
$ICI/video.sh "$B/images" "$ART/kame_lance_comparatif.mp4" "$PY"
$BL -P $ICI/planche_poses.py -- "$B/poses" >/dev/null
rm -f "$ART"/poses/kame_lance_estoc__*
# estoc : les cinq phases (et intermédiaires) rendues par kame_estoc/phases.py
$BL -P tools/animation/kame_estoc/phases.py -- "$B/phases_estoc" >/dev/null
lignes=()
for k in garde preparation propulsion contact fixation recuperation retour; do
	lignes+=("$k=$B/phases_estoc/${k}_face.png,$B/phases_estoc/${k}_profil.png,$B/phases_estoc/${k}_trois_quarts.png")
	for v in face profil trois_quarts; do cp "$B/phases_estoc/${k}_$v.png" "$ART/poses/kame_lance_estoc__${k}__$v.png"; done
done
"$PY" $ICI/planche.py "$ART/poses_cles_estoc.png" "kame_lance_estoc — phases (face, profil, trois quarts)" "${lignes[@]}"
for e in percee:extraction balayage:freinage; do
	g=${e%%:*}; r=${e##*:}; n=kame_lance_$g
	lignes=()
	for c in preparation:préparation contact:contact "$r:récupération ($r)"; do
		k=${c%%:*}
		lignes+=("${c#*:}=$B/poses/${n}__${k}__face.png,$B/poses/${n}__${k}__profil.png,$B/poses/${n}__${k}__trois_quarts.png")
		cp "$B/poses/${n}__${k}__"*.png "$ART/poses/"
	done
	"$PY" $ICI/planche.py "$ART/poses_cles_$g.png" "$n — poses clés (face, profil, trois quarts)" "${lignes[@]}"
done
cp "$B/kame_lance.glb" assets/personnages/kame/kame_lance.glb
cp "$B/kame_lance_travail.blend" "$ART/kame_lance_travail.blend"
echo "livré : assets/personnages/kame/kame_lance.glb, $ART/"
