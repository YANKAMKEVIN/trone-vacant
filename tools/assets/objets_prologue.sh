#!/usr/bin/env bash
# Prépare les objets 3D des lieux du prologue (modèles Higgsfield, moteur Meshy 7) pour le
# mobile : soudure des sommets, simplification légère, textures ramenées à 1024 ou 512 px
# selon la taille de l'objet, en JPEG. Sortie : assets/decor/prologue/<nom>.glb.
#
# Sources : branche claude/prologue-lieux-sources, dossier art/lieux_sources/objets/.
# Outil : @gltf-transform/cli 4 (npm i -g @gltf-transform/cli@4, ou GLTF_TRANSFORM=chemin).
#
# Usage : tools/assets/objets_prologue.sh <dossier des sources>
set -euo pipefail
SRC="${1:?Usage : objets_prologue.sh <dossier des sources>}"
GT="${GLTF_TRANSFORM:-gltf-transform}"
OUT="$(cd "$(dirname "$0")/../.." && pwd)/assets/decor/prologue"
mkdir -p "$OUT"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# nom : part des triangles gardée : taille de la couleur
OBJETS=(
	"lit:0.8:1024" "coffre:0.9:1024" "commode:0.9:1024" "chevet:0.9:512"
	"tambour:0.9:512" "estrade_griot:0.9:1024" "porte_palais:0.8:1024"
	"pilier_glyphes:0.9:1024" "jarre:1.0:512" "torche:1.0:512" "manguier:1.0:1024"
	"arche_fleuve:0.8:1024" "borne_glyphe:1.0:512" "fromager:1.0:1024" "fougere:1.0:512"
	"palmier:1.0:1024" "poteau_banniere:0.9:512" "vasque_feu:0.9:512"
)
for entry in "${OBJETS[@]}"; do
	IFS=: read -r name ratio color <<< "$entry"
	"$GT" weld "$SRC/$name.glb" "$TMP/a.glb" >/dev/null
	if [ "$ratio" != "1.0" ]; then
		"$GT" simplify "$TMP/a.glb" "$TMP/b.glb" --ratio "$ratio" --error 0.002 >/dev/null
	else
		cp "$TMP/a.glb" "$TMP/b.glb"
	fi
	# Les noms des textures Meshy ne disent pas leur rôle : toutes à la même taille.
	"$GT" resize "$TMP/b.glb" "$TMP/d.glb" --width "$color" --height "$color" >/dev/null
	# Tout en JPEG : le dessin peint, les normales et la rugosité ne portent pas de transparence.
	"$GT" jpeg "$TMP/d.glb" "$OUT/$name.glb" --quality 88 --formats "*" >/dev/null
	echo "$name : $(du -k "$OUT/$name.glb" | cut -f1) Ko"
done
