#!/usr/bin/env bash
# Prépare les objets 3D des lieux du chapitre 1 (modèles Higgsfield, moteur Meshy 7) pour le
# mobile : soudure des sommets, simplification légère, textures ramenées à 1024 ou 512 px
# selon la taille de l'objet, en JPEG. Sortie : assets/decor/chapitre1/<nom>.glb.
#
# Sources : branche claude/chapitre1-lieux-sources, dossier art/chapitre1/sources/objets/.
# Outils : @gltf-transform/cli 4 (npm i -g @gltf-transform/cli@4, ou GLTF_TRANSFORM=chemin) et
# tools/assets/simplifie_permissif.mjs (Node, mêmes dépendances).
#
# Usage : tools/assets/objets_chapitre1.sh <dossier des sources> [nom…]  (sans nom : tous)
set -euo pipefail
SRC="${1:?Usage : objets_chapitre1.sh <dossier des sources>}"
GT="${GLTF_TRANSFORM:-gltf-transform}"
OUT="$(cd "$(dirname "$0")/../.." && pwd)/assets/decor/chapitre1"
mkdir -p "$OUT"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
SELECTION=()

# nom : part des triangles gardée : taille de la couleur [: p = simplification permissive, à travers
# les coutures d'UV, pour les modèles que la simplification ordinaire ne réduit pas]
OBJETS=(
	"pin_tordu:0.3:1024:p" "stele_glyphes:0.25:512" "grande_stele:0.5:1024" "pont_corde:0.3:1024"
	"grande_maison:0.6:1024" "porte_monastere:0.5:1024:p" "foyer_pierre:0.5:512"
	"pilier_sculpte:0.5:512" "ratelier_lances:0.5:512" "poteau_entrainement:0.4:512"
	"mannequin_paille:0.4:512"
)
shift
for entry in "${OBJETS[@]}"; do
	if [ $# -gt 0 ] && [[ " $* " != *" ${entry%%:*} "* ]]; then continue; fi
	SELECTION+=("$entry")
done
for entry in "${SELECTION[@]}"; do
	IFS=: read -r name ratio color mode <<< "$entry"
	"$GT" weld "$SRC/$name.glb" "$TMP/a.glb" >/dev/null
	if [ "${mode:-}" = "p" ]; then
		node "$(dirname "$0")/simplifie_permissif.mjs" "$TMP/a.glb" "$TMP/b.glb" "$ratio" 0.01
	elif [ "$ratio" != "1.0" ]; then
		# Petits objets très réduits : tolérance plus large pour atteindre la part demandée.
		error=0.002; if awk "BEGIN{exit !($ratio < 0.5)}"; then error=0.03; fi
		"$GT" simplify "$TMP/a.glb" "$TMP/b.glb" --ratio "$ratio" --error "$error" >/dev/null
	else
		cp "$TMP/a.glb" "$TMP/b.glb"
	fi
	# Les noms des textures Meshy ne disent pas leur rôle : toutes à la même taille.
	"$GT" resize "$TMP/b.glb" "$TMP/d.glb" --width "$color" --height "$color" >/dev/null
	# Tout en JPEG : le dessin peint, les normales et la rugosité ne portent pas de transparence.
	"$GT" jpeg "$TMP/d.glb" "$OUT/$name.glb" --quality 88 --formats "*" >/dev/null
	echo "$name : $(du -k "$OUT/$name.glb" | cut -f1) Ko"
done
