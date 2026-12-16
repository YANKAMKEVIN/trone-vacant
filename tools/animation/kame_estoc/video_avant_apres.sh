#!/usr/bin/env bash
# Vidéo muette avant/après de l'estoc : en haut l'ancienne livraison, en bas la nouvelle, trois vues
# (face | profil | trois quarts), vitesse ×1 puis ralenti ×0,25, en lumière simple puis du jeu.
# Tout en arrière-plan (blender -b), sans fenêtre ni son.
# Usage : video_avant_apres.sh <glb_avant> <glb_apres> <sortie.mp4> <python_avec_pillow>
set -euo pipefail
AVANT="$1"; APRES="$2"; SORTIE="$3"; PY="${4:-python3}"
ICI="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
BL="blender -b --factory-startup -noaudio"
LISTE="$TMP/liste.txt"; : > "$LISTE"
carton() {
	(cd "$ICI/../kame_lance" && "$PY" carton.py "$1" "$TMP/$2.png" 1280)
	ffmpeg -loglevel error -y -loop 1 -t 1.5 -i "$TMP/$2.png" -r 60 -pix_fmt yuv420p \
		-c:v libx264 -an "$TMP/$2.mp4"
	echo "file '$TMP/$2.mp4'" >> "$LISTE"
}
for lum in studio jeu; do
	$BL -P "$ICI/video_avant_apres.py" -- "$AVANT" creux "$TMP/$lum/avant" $lum >/dev/null
	$BL -P "$ICI/video_avant_apres.py" -- "$APRES" poing "$TMP/$lum/apres" $lum >/dev/null
	for vitesse in 1 4; do
		[ "$vitesse" = 1 ] && v="vitesse x1" || v="ralenti x0,25"
		[ "$lum" = studio ] && l="lumière simple" || l="lumière de jeu"
		carton "estoc — haut : avant, bas : après — $v — $l" "${lum}_${vitesse}_titre"
		ffmpeg -loglevel error -y \
			-framerate 60 -i "$TMP/$lum/avant/face/%04d.png" -framerate 60 -i "$TMP/$lum/avant/profil/%04d.png" \
			-framerate 60 -i "$TMP/$lum/avant/trois_quarts/%04d.png" \
			-framerate 60 -i "$TMP/$lum/apres/face/%04d.png" -framerate 60 -i "$TMP/$lum/apres/profil/%04d.png" \
			-framerate 60 -i "$TMP/$lum/apres/trois_quarts/%04d.png" \
			-filter_complex "[0][1][2]hstack=inputs=3[h];[3][4][5]hstack=inputs=3[b];[h][b]vstack,setpts=${vitesse}*PTS,fps=60,tpad=stop_mode=clone:stop_duration=0.6,scale=1920:1280" \
			-pix_fmt yuv420p -c:v libx264 -crf 18 -an "$TMP/${lum}_${vitesse}.mp4"
		echo "file '$TMP/${lum}_${vitesse}.mp4'" >> "$LISTE"
	done
done
ffmpeg -loglevel error -y -f concat -safe 0 -i "$LISTE" -c copy -an "$SORTIE"
rm -rf "$TMP"
echo "vidéo : $SORTIE"
