#!/usr/bin/env bash
# Cuit la lumière indirecte d'un lieu (LightmapGI) : docs/tech/lumiere.md.
# Lance l'éditeur sous Xvfb (Vulkan logiciel lavapipe sans carte graphique, ou la carte du Mac)
# avec l'extension addons/cuisson_lumiere ; écrit le fichier de `lumiere_cuite.fichier` du lieu
# et sa carte .exr, puis allège la carte (tools/lumiere/alleger.sh).
# Usage : tools/cuire_lumiere.sh <lieu> [éclairage] [moment]
#         tools/cuire_lumiere.sh --plein-air <lieu>…   les quatre moments de chaque lieu, en une
#                                                     seule séance de l'éditeur
# (un lieu en plein air cuit une carte par moment : matin, jour, soir, nuit).
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
USAGE="Usage : tools/cuire_lumiere.sh <lieu> [éclairage] [moment] | --plein-air <lieu>…"
if [ "${1:-}" = "--plein-air" ]; then
	shift
	[ "$#" -gt 0 ] || { echo "$USAGE" >&2; exit 2; }
	CIBLES=()
	for lieu in "$@"; do
		for moment in matin jour soir nuit; do CIBLES+=("$lieu::$moment"); done
	done
	CIBLE="$(IFS=,; echo "${CIBLES[*]}")"
else
	LIEU="${1:?$USAGE}"
	CIBLE="$LIEU${2:+:$2}${3:+:$3}"
	[ -n "${3:-}" ] && [ -z "${2:-}" ] && CIBLE="$LIEU::$3"
fi
ATTENDUES="$(tr ',' '\n' <<<"$CIBLE" | wc -l)"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
# L'éditeur peut réécrire l'import des textures des objets à leur premier usage en 3D : ces
# retouches sans rapport avec la cuisson sont annulées à la fin.
# macOS n'a pas « timeout » : sans lui ni « gtimeout » (coreutils), la cuisson n'est pas bornée.
LIMITE="$(command -v timeout || command -v gtimeout || true)"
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
	${LIMITE:+"$LIMITE" "${CUISSON_TIMEOUT:-$((1800 * ATTENDUES))}"} "${RUN[@]}" -- "--cuire-lumiere=$CIBLE" 2>&1 \
		| tee "$LOG"
	grep -q "Lumière cuite" "$LOG" && break
	grep -q "handle_crash" "$LOG" || break
	echo "L'éditeur est tombé (essai $essai), nouveau lancement" >&2
done
set -e
for f in $(git diff --name-only -- '*.import' 2>/dev/null || true); do
	case "$f" in assets/lumiere/*) ;; *) grep -qxF "$f" <<<"$AVANT" || git checkout -q -- "$f" ;; esac
done
# Chaque carte écrite pèse surtout des texels jamais lus (objets peints) : on l'allège.
CUITES="$(sed -n 's/.*Lumière cuite : \(res:[^ ]*\.lmbake\).*/\1/p' "$LOG")"
[ -n "$CUITES" ] || exit 1
# shellcheck disable=SC2086
GODOT="$GODOT" tools/lumiere/alleger.sh $CUITES
# Réimport : la carte .exr devient une texture compressée pour le téléphone.
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
FAITES="$(wc -l <<<"$CUITES")"
if [ "$FAITES" -lt "$ATTENDUES" ]; then
	echo "Cuisson incomplète : $FAITES carte(s) sur $ATTENDUES" >&2
	exit 1
fi
exit 0
