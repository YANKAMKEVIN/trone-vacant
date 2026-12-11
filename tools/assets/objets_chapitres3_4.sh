#!/usr/bin/env bash
# Prépare les objets 3D des lieux des chapitres 3 et 4 (lot B2 : TRELLIS sur Kaggle, licence MIT,
# déjà allégés à 12 000 triangles et 1024 px par tools/image3d/kaggle/lancer.sh) pour le mobile :
# soudure des sommets, simplification des petits objets, couleur à 1024 ou 512 px, tout en JPEG.
# Sortie : assets/decor/chapitre3/<nom>.glb (la Source) ou assets/decor/chapitre4/<nom>.glb (Kossa).
#
# Sources : dossier partagé du projet, trone-vacant/b2/objets_3d/ (copie des GLB de lancer.sh).
# Outils : @gltf-transform/cli 4 (npm i -g @gltf-transform/cli@4, ou GLTF_TRANSFORM=chemin) et
# tools/assets/simplifie_permissif.mjs (Node, mêmes dépendances).
#
# Usage : tools/assets/objets_chapitres3_4.sh <dossier des sources> [nom…]  (sans nom : tous)
set -euo pipefail
SRC="${1:?Usage : objets_chapitres3_4.sh <dossier des sources>}"
GT="${GLTF_TRANSFORM:-gltf-transform}"
RACINE="$(cd "$(dirname "$0")/../.." && pwd)/assets/decor"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# nom : chapitre : part des triangles gardée : taille de la couleur
OBJETS=(
	"bassin_sacre:3:1.0:1024" "pierre_glyphes:3:0.6:512" "autel_offrandes:3:0.6:1024"
	"frangipanier:3:1.0:1024" "ruche_paille:3:0.5:512" "passerelle_bambou:3:1.0:1024"
	"etagere_remedes:3:0.6:1024" "lampe_huile:3:0.4:512" "coffre_indigo:4:0.5:512"
	"tour_guet:4:1.0:1024" "pont_emporte:4:1.0:1024" "case_pilotis:4:1.0:1024"
	"pirogue:4:0.6:512" "filets_peche:4:0.8:1024" "jarre_kossa:4:0.4:512"
)
shift
for entry in "${OBJETS[@]}"; do
	if [ $# -gt 0 ] && [[ " $* " != *" ${entry%%:*} "* ]]; then continue; fi
	IFS=: read -r name chapter ratio color <<< "$entry"
	OUT="$RACINE/chapitre$chapter"
	mkdir -p "$OUT"
	"$GT" weld "$SRC/$name.glb" "$TMP/a.glb" >/dev/null
	if [ "$ratio" != "1.0" ]; then
		# TRELLIS coupe ses UV à chaque triangle : la simplification ordinaire ne réduit rien, la
		# permissive passe à travers les coutures.
		node "$(dirname "$0")/simplifie_permissif.mjs" "$TMP/a.glb" "$TMP/b.glb" "$ratio" 0.01
	else
		cp "$TMP/a.glb" "$TMP/b.glb"
	fi
	"$GT" resize "$TMP/b.glb" "$TMP/d.glb" --width "$color" --height "$color" >/dev/null
	"$GT" jpeg "$TMP/d.glb" "$OUT/$name.glb" --quality 88 --formats "*" >/dev/null
	echo "chapitre$chapter/$name : $(du -k "$OUT/$name.glb" | cut -f1) Ko"
done

# Variantes légères pour les semis de décor (une instance par plante, des dizaines par lieu) :
# la fougère du prologue réduite à ~1 100 triangles.
if [ $# -eq 0 ] || [[ " $* " == *" fougere_semis "* ]]; then
	FOUGERE="$RACINE/prologue/fougere.glb"
	"$GT" weld "$FOUGERE" "$TMP/a.glb" >/dev/null
	node "$(dirname "$0")/simplifie_permissif.mjs" "$TMP/a.glb" "$TMP/b.glb" 0.15 0.02
	"$GT" copy "$TMP/b.glb" "$RACINE/chapitre3/fougere_semis.glb" >/dev/null
	echo "chapitre3/fougere_semis : $(du -k "$RACINE/chapitre3/fougere_semis.glb" | cut -f1) Ko"
fi
