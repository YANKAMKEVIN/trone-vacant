#!/usr/bin/env bash
# Prépare les objets 3D des lieux du chapitre 2 (modèles Higgsfield, Meshy « image vers 3D ») pour le
# mobile : soudure des sommets, simplification légère, textures ramenées à 1024 ou 512 px
# selon la taille de l'objet, en JPEG. Sortie : assets/decor/chapitre2/<nom>.glb.
#
# Sources : branche claude/chapitre2-lieux-sources, dossier art/chapitre2/sources/objets/.
# Outils : @gltf-transform/cli 4 (npm i -g @gltf-transform/cli@4, ou GLTF_TRANSFORM=chemin) et
# tools/assets/simplifie_permissif.mjs (Node, mêmes dépendances).
#
# Usage : tools/assets/objets_chapitre2.sh <dossier des sources> [nom…]  (sans nom : tous)
set -euo pipefail
SRC="${1:?Usage : objets_chapitre2.sh <dossier des sources>}"
GT="${GLTF_TRANSFORM:-gltf-transform}"
OUT="$(cd "$(dirname "$0")/../.." && pwd)/assets/decor/chapitre2"
mkdir -p "$OUT"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
SELECTION=()

# nom : part des triangles gardée : taille de la couleur [: p = simplification permissive, à travers
# les coutures d'UV, pour les modèles que la simplification ordinaire ne réduit pas]
OBJETS=(
	"nid_aigle:0.4:1024" "cairn_fanions:0.4:1024" "fourneau_forge:0.5:1024" "enclume_billot:0.4:512"
	"soufflet_peau:0.4:512" "ratelier_outils:0.4:512" "tas_charbon:0.3:512" "tente_peaux:0.4:1024"
	"barricade_pieux:0.4:1024" "poteau_cornes:0.4:512"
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
