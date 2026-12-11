#!/usr/bin/env bash
# Planches des attaques de Kamé et d'Alma adultes : chaque frappe, technique, voie et attaque liée
# jouée sur place dans la salle du trône, en vrai rendu du jeu (Vulkan mobile, lavapipe logiciel
# sous Xvfb, sans carte graphique), trois images par attaque (élan, coup, suite).
# Résultat : build/captures/attaques/planche_{kame,alma,liees}.png (environ une heure en logiciel).
# Usage : tools/planche_attaques.sh [--techniques=a,b] [autres options de capture_attaques.gd]
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
if [ -f /opt/lavapipe/lvp_icd.json ]; then
	export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
fi
export LANG=fr_FR.UTF-8
rm -rf build/captures/attaques
timeout "${PLANCHE_TIMEOUT:-6000}" xvfb-run -a -s "-screen 0 1920x1080x24" \
	"$GODOT" --path . --audio-driver Dummy --fixed-fps 60 --resolution 1600x900 \
	-s tools/capture/capture_attaques.gd -- --jumeaux --adultes --sur-place --sans-hud "$@"
python3 tools/capture/planche_attaques.py build/captures/attaques
