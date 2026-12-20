#!/usr/bin/env bash
# Le bot joue une rencontre entière dans le vrai jeu (écran de combat, IA des deux côtés), sans
# écran et à vitesse maximale, et vérifie qu'elle se termine sans erreur de script.
# Usage : tools/bot_combat.sh [rencontre] [parade|esquive|manette] [histoire]   (défaut : essai_capitaine ;
#   data/battle/rencontres.json). Le second argument : le bot pare (ou esquive) chaque coup ennemi
#   dans la vraie fenêtre de défense, pile à l'impact ; « manette » : le combat est joué comme par
#   une personne, avec des événements de manette seulement (docs/tech/manette.md). « histoire » :
#   le combat se joue en mode histoire (docs/tech/combat.md, difficulté).
set -euo pipefail
# macOS n'a pas « timeout » : « gtimeout » (coreutils) sinon, et sans l'un ni l'autre le parcours n'est pas borné.
LIMITE="$(command -v timeout || command -v gtimeout || true)"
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
source tools/ci/bot_journal.sh
journal_init "combat-$ENCOUNTER$(printf '%s' "${*:2}" | tr -c 'A-Za-z0-9' '_')"
set +e
${LIMITE:+"$LIMITE" 300} "$GODOT" --headless --fixed-fps 60 --path . -- "--combat=$ENCOUNTER" --bot=combat ${DEFENSE[@]+"${DEFENSE[@]}"} 2>&1 | tee "$LOG"
CODE=${PIPESTATUS[0]}
JOURNAL_CODE=$CODE
set -e
if grep -qE "SCRIPT ERROR|Parse Error|Failed to load script|refusée" "$LOG"; then
	journal_cause "erreur de script ou action refusée"
	echo "Erreur pendant le combat" >&2
	exit 1
fi
grep -qE "^Combat $ENCOUNTER : (victoire|defaite)" "$LOG" || { journal_cause "combat non fini"; echo "Le combat n'a pas fini ($CODE)" >&2; exit 1; }
exit "$CODE"
