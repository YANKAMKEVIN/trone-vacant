#!/usr/bin/env bash
# Lance un lot image → 3D sur la carte graphique gratuite de Kaggle, puis rapatrie et allège les GLB.
#
# Prérequis (une fois) : compte Kaggle avec téléphone vérifié (carte graphique et Internet), jeton
# d'API créé dans Kaggle > Settings > API et posé dans ~/.kaggle/ (access_token ou kaggle.json),
# CLI : python3.11 -m venv ~/dev/outils-3d/venv-kaggle && ~/dev/outils-3d/venv-kaggle/bin/pip install kaggle six
#
# Usage : tools/image3d/kaggle/lancer.sh <dossier d'images> <dossier de sortie> [trellis|hunyuan]
#   trellis (défaut) : licence MIT, droits verts. SIMPLIFY=0.5 TEXTURE_SOURCE=2048 : sortie fine (héros).
#   hunyuan : licence hors UE, volumes provisoires.
# Un carnet et un jeu de données par lot (IMAGE3D_LOT, sinon le nom du dossier d'images), pour que
# plusieurs lots tournent en même temps sans s'écraser : image3d-<lot> et image3d-lot-<lot>.
# Sortie : <sortie>/brut/*.glb (tels que générés), <sortie>/*.glb (allégés), <sortie>/*_planche.png.
set -euo pipefail
IMAGES="$(cd "${1:?dossier des images}" && pwd)"
SORTIE="${2:?dossier de sortie}"
MOTEUR="${3:-trellis}"
KAGGLE="${KAGGLE:-$HOME/dev/outils-3d/venv-kaggle/bin/kaggle}"
BLENDER="${BLENDER:-$(command -v blender || echo /Applications/Blender.app/Contents/MacOS/Blender)}"
TRIANGLES="${TRIANGLES:-12000}"
TEXTURE="${TEXTURE:-1024}"
ICI="$(cd "$(dirname "$0")" && pwd)"
if [ "$MOTEUR" != trellis ] && [ "$MOTEUR" != hunyuan ]; then echo "moteur inconnu : $MOTEUR" >&2; exit 2; fi
UTIL="${KAGGLE_USERNAME:-$("$KAGGLE" config view 2>/dev/null | awk -F': ' '/username/{print $2}')}"
[ -n "$UTIL" ] || { echo "Compte Kaggle introuvable : jeton dans ~/.kaggle/ ou KAGGLE_USERNAME." >&2; exit 2; }
LOT="$(printf '%s' "${IMAGE3D_LOT:-$(basename "$IMAGES")}" | tr 'A-Z_ ' 'a-z--' | tr -cd 'a-z0-9-' | cut -c1-40)"
[ -n "$LOT" ] || { echo "nom de lot vide" >&2; exit 2; }
JEU="$UTIL/image3d-lot-$LOT"; CARNET="$UTIL/image3d-$LOT"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/jeu" "$TMP/carnet" "$SORTIE/brut"

# 1. Les images (jeu de données privé, une nouvelle version à chaque lot).
find "$IMAGES" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) -exec cp {} "$TMP/jeu/" \;
[ -n "$(ls "$TMP/jeu")" ] || { echo "aucune image dans $IMAGES" >&2; exit 2; }
[ -f "$IMAGES/multi.txt" ] && cp "$IMAGES/multi.txt" "$TMP/jeu/"
echo "$MOTEUR" > "$TMP/jeu/moteur.txt"
# Finesse de la sortie TRELLIS (SIMPLIFY : part des faces retirées ; TEXTURE_SOURCE : côté de la texture).
echo "${SIMPLIFY:-0.95} ${TEXTURE_SOURCE:-1024}" > "$TMP/jeu/qualite.txt"
printf '{"title": "image3d-lot-'"$LOT"'", "id": "%s", "licenses": [{"name": "other"}]}\n' "$JEU" > "$TMP/jeu/dataset-metadata.json"
if "$KAGGLE" datasets status "$JEU" >/dev/null 2>&1; then
	"$KAGGLE" datasets version -p "$TMP/jeu" -m "lot $(date +%F_%H%M)" -r skip >/dev/null
else
	"$KAGGLE" datasets create -p "$TMP/jeu" -r skip >/dev/null
fi
until [ "$("$KAGGLE" datasets status "$JEU" 2>/dev/null)" = "ready" ]; do sleep 10; done
echo "images envoyées ($(ls "$TMP/jeu" | grep -vc -e moteur.txt -e qualite.txt -e dataset-metadata.json))"

# 2. Le carnet, sur carte T4, Internet ouvert (installation des modèles).
cp "$ICI/generer.py" "$TMP/carnet/"
cat > "$TMP/carnet/kernel-metadata.json" <<JSON
{"id": "$CARNET", "title": "image3d-$LOT", "code_file": "generer.py", "language": "python",
 "kernel_type": "script", "is_private": true, "enable_gpu": true, "enable_internet": true,
 "dataset_sources": ["$JEU"], "competition_sources": [], "kernel_sources": []}
JSON
POUSSE="$("$KAGGLE" kernels push -p "$TMP/carnet" --accelerator NvidiaTeslaT4 2>&1)"
if echo "$POUSSE" | grep -qi "error"; then
	# Ex. compte trop récent, téléphone non vérifié : Kaggle refuse de lancer le carnet.
	echo "Kaggle refuse le carnet : $POUSSE" >&2; exit 1
fi
echo "carnet lancé : https://www.kaggle.com/code/$CARNET"
while :; do
	ETAT="$("$KAGGLE" kernels status "$CARNET" 2>/dev/null || true)"
	if echo "$ETAT" | grep -qi "complete"; then break; fi
	if [ -z "$ETAT" ] || echo "$ETAT" | grep -qi "not found"; then
		ABSENT=$((${ABSENT:-0} + 1))
		[ "$ABSENT" -lt 10 ] || { echo "carnet introuvable sur Kaggle" >&2; exit 1; }
	fi
	if echo "$ETAT" | grep -qiE "error|cancel"; then
		"$KAGGLE" kernels output "$CARNET" -p "$SORTIE/brut" >/dev/null 2>&1 || true
		echo "le carnet a échoué : $ETAT ; journal dans $SORTIE/brut" >&2
		exit 1
	fi
	sleep 60
done

# 3. Rapatriement, allègement et planche de contrôle.
"$KAGGLE" kernels output "$CARNET" -p "$SORTIE/brut" >/dev/null
cat "$SORTIE/brut/rapport.txt"
for glb in "$SORTIE"/brut/*.glb; do
	[ -e "$glb" ] || continue
	nom="$(basename "$glb" .glb)"
	"$BLENDER" -b -P "$ICI/../blender_alleger.py" -- "$glb" "$SORTIE/$nom.glb" "$TRIANGLES" "$TEXTURE" >/dev/null
	"$BLENDER" -b -P "$ICI/../blender_rendu.py" -- "$SORTIE/$nom.glb" "$SORTIE/${nom}_planche.png" >/dev/null
	echo "$SORTIE/$nom.glb"
done
