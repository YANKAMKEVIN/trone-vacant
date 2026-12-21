#!/usr/bin/env bash
# Bande-annonce Play Store du Trône vacant 2D : chaque plan de data/boutique/bande_annonce.json est filmé dans le
# vrai jeu (Xvfb, Godot Movie Maker, 1920×1080, 30 i/s, son coupé : pilote Dummy, la piste du moteur n'est pas
# gardée), puis tools/boutique_montage.py monte. Usage : tools/boutique_bande_annonce.sh [fr|en]
# Sortie : build/trailer/<langue>/bande_annonce.mp4
set -euo pipefail
cd "$(dirname "$0")/.."
LANG_ID="${1:-fr}"
GODOT="${GODOT:-godot}"
XVFB="${XVFB:-xvfb-run}"
command -v "$XVFB" >/dev/null || { echo "Un écran virtuel Xvfb est requis." >&2; exit 2; }
LOG="build/trailer/$LANG_ID/journal.log"
mkdir -p "build/trailer/$LANG_ID"
: > "$LOG"
for id in $(python3 -c "import json;print(' '.join(p['id'] for p in json.load(open('data/boutique/bande_annonce.json'))['plans']))"); do
	dir="build/trailer/$LANG_ID/$id"
	rm -rf "$dir"; mkdir -p "$dir"
	"$XVFB" -a -s "-screen 0 1920x1080x24" "$GODOT" --audio-driver Dummy --path . --resolution 1920x1080 \
		--fixed-fps 30 --write-movie "$dir/f.png" \
		-s tools/capture/trailer_2d.gd -- "--langue=$LANG_ID" "--plan=$id" "--sortie=res://$dir/depart.txt" 2>&1 | tee -a "$LOG" || true
	# Movie Maker numérote f00000000.png ; le montage attend f########.png (même schéma)
	ls "$dir" | head -3
done
if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error|Failed to load script' "$LOG"; then
	echo "Erreurs de script dans $LOG" >&2
fi
python3 tools/boutique_montage.py "$LANG_ID"
