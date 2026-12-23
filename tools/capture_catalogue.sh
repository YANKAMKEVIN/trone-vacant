#!/usr/bin/env bash
# Contrôle local sans fenêtre et sans audio ; images uniquement sous écran virtuel Xvfb.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
python3 tools/audit/catalogue_mouvements.py
"$GODOT" --headless --audio-driver Dummy --path . --import > build/qualite-import.log 2>&1
LOG="build/catalogue_capture.log"
if [ "${1:-}" = "--images" ]; then
	FOLDER="build/captures/catalogue_qualite"
else
	FOLDER="build/controle_mouvements"
fi
mkdir -p "$FOLDER"
rm -f "$FOLDER/mouvements.json"
set +e
if [ "${1:-}" = "--images" ]; then
	command -v xvfb-run >/dev/null || { echo "Images : Xvfb requis, aucune fenêtre locale ouverte."; exit 2; }
	xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --audio-driver Dummy --path . \
		--fixed-fps 60 --quit-after 120000 --resolution 960x540 \
		-s tools/capture/capture_mouvements.gd -- --catalogue
else
	"$GODOT" --headless --audio-driver Dummy --path . --fixed-fps 60 --quit-after 120000 \
		-s tools/capture/capture_mouvements.gd -- --catalogue --controle
fi 2>&1 | tee "$LOG"
CODE=${PIPESTATUS[0]}
set -e
if [ "$CODE" -ne 0 ] || grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error' "$LOG"; then
	echo "Échec du contrôle des mouvements" >&2
	exit 1
fi

python3 - "${1:-}" <<'PYCODE'
import json, pathlib, sys
images = sys.argv[1] == '--images'
folder = pathlib.Path('build/captures/catalogue_qualite' if images else 'build/controle_mouvements')
manifest = json.loads((folder / 'mouvements.json').read_text())
assert len(manifest) == 226, f"Catalogue incomplet : {len(manifest)}"
assert len({r['technique'] for r in manifest}) == 226
assert all(r['rendu'] == images for r in manifest)
assert all(r['impact_s'] >= 0 for r in manifest), 'Contact jamais annoncé'
assert all(abs(r['phases_s'][1] - r['contacts_s'][0]) < 0.2
           for r in manifest if r['contacts_s']), 'Prise de vue hors du contact réel'
if images:
    assert all((folder / (r['technique']+'_'+str(n)+'.png')).is_file()
               for r in manifest for n in range(3)), 'Capture manquante'
print('Catalogue validé : 226 fiches ; images :', images)
PYCODE
