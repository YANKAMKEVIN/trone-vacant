#!/usr/bin/env bash
# Le bot joue une rencontre entière dans le vrai jeu (écran de combat, IA des deux côtés), sans
# écran et à vitesse maximale, et vérifie qu'elle se termine sans erreur de script.
# Usage : tools/bot_combat.sh [rencontre]   (défaut : essai_capitaine ; data/battle/rencontres.json)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
ENCOUNTER="${1:-essai_capitaine}"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
set +e
timeout 300 "$GODOT" --headless --fixed-fps 60 --path . -- "--combat=$ENCOUNTER" --bot=combat 2>&1 | tee "$LOG"
CODE=${PIPESTATUS[0]}
set -e
if grep -qE "SCRIPT ERROR|Parse Error|Failed to load script|refusée" "$LOG"; then
	echo "Erreur pendant le combat" >&2
	exit 1
fi
grep -qE "^Combat $ENCOUNTER : (victoire|defaite)" "$LOG" || { echo "Le combat n'a pas fini ($CODE)" >&2; exit 1; }
exit "$CODE"
