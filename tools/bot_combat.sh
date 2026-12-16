#!/usr/bin/env bash
# Le bot joue une rencontre entière dans le vrai jeu (écran de combat, IA des deux côtés), sans
# écran et à vitesse maximale, et vérifie qu'elle se termine sans erreur de script.
# Usage : tools/bot_combat.sh [rencontre] [parade|esquive|manette] [histoire]   (défaut : essai_capitaine ;
#   data/battle/rencontres.json). Le second argument : le bot pare (ou esquive) chaque coup ennemi
#   dans la vraie fenêtre de défense, pile à l'impact ; « manette » : le combat est joué comme par
#   une personne, avec des événements de manette seulement (docs/tech/manette.md). « histoire » :
#   le combat se joue en mode histoire (docs/tech/combat.md, difficulté).
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
ENCOUNTER="${1:-essai_capitaine}"
DEFENSE=()
for ARG in "${@:2}"; do
	case "$ARG" in
		manette) DEFENSE+=("--manette") ;;
		histoire|normale) DEFENSE+=("--difficulte=$ARG") ;;
		"") ;;
		*) DEFENSE+=("--defense=$ARG") ;;
	esac
done
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
set +e
timeout 300 "$GODOT" --headless --fixed-fps 60 --path . -- "--combat=$ENCOUNTER" --bot=combat ${DEFENSE[@]+"${DEFENSE[@]}"} 2>&1 | tee "$LOG"
CODE=${PIPESTATUS[0]}
set -e
if grep -qE "SCRIPT ERROR|Parse Error|Failed to load script|refusée" "$LOG"; then
	echo "Erreur pendant le combat" >&2
	exit 1
fi
grep -qE "^Combat $ENCOUNTER : (victoire|defaite)" "$LOG" || { echo "Le combat n'a pas fini ($CODE)" >&2; exit 1; }
exit "$CODE"
