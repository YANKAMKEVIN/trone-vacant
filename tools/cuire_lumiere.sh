#!/usr/bin/env bash
# Cuit la lumière indirecte d'un lieu (LightmapGI) : docs/tech/lumiere.md.
# Lance l'éditeur sous Xvfb (Vulkan logiciel lavapipe sans carte graphique, ou la carte du Mac)
# avec l'extension addons/cuisson_lumiere ; écrit le fichier de `lumiere_cuite.fichier` du lieu
# et sa carte .exr. Usage : tools/cuire_lumiere.sh <lieu> [éclairage] [moment]
# (un lieu en plein air cuit une carte par moment : matin, jour, soir, nuit).
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
LIEU="${1:?Usage : tools/cuire_lumiere.sh <lieu> [éclairage] [moment]}"
CIBLE="$LIEU${2:+:$2}${3:+:$3}"
[ -n "${3:-}" ] && [ -z "${2:-}" ] && CIBLE="$LIEU::$3"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
# L'éditeur peut réécrire l'import des textures des objets à leur premier usage en 3D : ces
# retouches sans rapport avec la cuisson sont annulées à la fin.
AVANT="$(git diff --name-only -- '*.import' 2>/dev/null || true)"
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
RUN=("$GODOT" --editor --path . --audio-driver Dummy --resolution 1280x720)
if [ "$(uname)" != "Darwin" ]; then
	RUN=(xvfb-run -a -s "-screen 0 1280x720x24" "${RUN[@]}")
fi
set +e
# L'éditeur sous Vulkan logiciel tombe parfois au démarrage : trois lancements au plus.
for essai in 1 2 3; do
	timeout "${CUISSON_TIMEOUT:-1800}" "${RUN[@]}" -- "--cuire-lumiere=$CIBLE" 2>&1 | tee "$LOG"
	CODE=${PIPESTATUS[0]}
	grep -q "Lumière cuite" "$LOG" && break
	grep -q "handle_crash" "$LOG" || break
	echo "L'éditeur est tombé (essai $essai), nouveau lancement" >&2
done
set -e
for f in $(git diff --name-only -- '*.import' 2>/dev/null || true); do
	case "$f" in assets/lumiere/*) ;; *) grep -qxF "$f" <<<"$AVANT" || git checkout -q -- "$f" ;; esac
done
grep -q "Lumière cuite" "$LOG" || exit 1
# Réimport : la carte .exr devient une texture compressée pour le téléphone.
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
exit 0
