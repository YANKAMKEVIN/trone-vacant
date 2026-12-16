#!/usr/bin/env bash
# Vidéo comparative sans audio : pour chaque geste, face | profil | trois quarts côte à côte,
# vitesse ×1 puis ralenti ×0,25 (images répétées, aucune interpolation ni effet).
# Usage : video.sh <dossier_images> <sortie.mp4> <python_avec_pillow>
set -euo pipefail
IMAGES="$1"; SORTIE="$2"; PY="${3:-python3}"
ICI="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
LISTE="$TMP/liste.txt"; : > "$LISTE"
carton() { # texte, fichier
	"$PY" "$ICI/carton.py" "$1" "$TMP/$2.png"
	ffmpeg -loglevel error -y -loop 1 -t 1.2 -i "$TMP/$2.png" -r 60 -pix_fmt yuv420p \
		-c:v libx264 -an "$TMP/$2.mp4"
	echo "file '$TMP/$2.mp4'" >> "$LISTE"
}
for g in estoc percee balayage; do
	n="kame_lance_$g"
	for vitesse in 1 4; do
		[ "$vitesse" = 1 ] && libelle="vitesse x1" || libelle="ralenti x0,25"
		carton "$n — $libelle (face | profil | trois quarts)" "${g}_${vitesse}_titre"
		ffmpeg -loglevel error -y -framerate 60 -i "$IMAGES/$n/face/%04d.png" \
			-framerate 60 -i "$IMAGES/$n/profil/%04d.png" \
			-framerate 60 -i "$IMAGES/$n/trois_quarts/%04d.png" \
			-filter_complex "[0][1][2]hstack=inputs=3,setpts=${vitesse}*PTS,fps=60,tpad=stop_mode=clone:stop_duration=0.5,scale=1920:640" \
			-pix_fmt yuv420p -c:v libx264 -crf 18 -an "$TMP/${g}_${vitesse}.mp4"
		echo "file '$TMP/${g}_${vitesse}.mp4'" >> "$LISTE"
	done
done
ffmpeg -loglevel error -y -f concat -safe 0 -i "$LISTE" -c copy -an "$SORTIE"
rm -rf "$TMP"
echo "vidéo : $SORTIE"
