#!/usr/bin/env bash
# Prépare les objets 3D de la salle du trône (modèles Runway, moteur Tripo) pour le mobile :
# soudure des sommets, simplification (meshoptimizer, garde les UV), textures ramenées à
# 1024 px (2048 pour la couleur du trône, objet principal). Sortie : assets/decor/salle_du_trone/.
#
# Sources : branche claude/objets-salle-sources, dossier art/objets_sources/ (fichiers bruts
# de Runway, 2048 px, 20 000 à 58 000 triangles).
# Outil : @gltf-transform/cli 4 (npm i -g @gltf-transform/cli@4, ou GLTF_TRANSFORM=chemin).
#
# Usage : tools/assets/objets_salle.sh <dossier des sources>
set -euo pipefail
SRC="${1:?Usage : objets_salle.sh <dossier des sources>}"
GT="${GLTF_TRANSFORM:-gltf-transform}"
OUT="$(cd "$(dirname "$0")/../.." && pwd)/assets/decor/salle_du_trone"
mkdir -p "$OUT"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# nom : part des triangles gardée : taille de la couleur
OBJETS=(
	"trone_lions:0.45:2048"
	"lion_couche:0.36:1024"
	"colonne:0.36:1024"
	"brasero:0.30:1024"
	"sphere_cristal:0.42:1024"
	"vase:0.34:1024"
)
for entry in "${OBJETS[@]}"; do
	IFS=: read -r name ratio color <<< "$entry"
	"$GT" weld "$SRC/$name.glb" "$TMP/a.glb" >/dev/null
	"$GT" simplify "$TMP/a.glb" "$TMP/b.glb" --ratio "$ratio" --error 0.01 >/dev/null
	"$GT" resize "$TMP/b.glb" "$TMP/c.glb" --width 1024 --height 1024 \
		--pattern "{ORM_*,NormalGL_*}" >/dev/null
	"$GT" resize "$TMP/c.glb" "$OUT/$name.glb" --width "$color" --height "$color" \
		--pattern "Color_*" >/dev/null
	echo "$name : $(du -k "$OUT/$name.glb" | cut -f1) Ko"
done
