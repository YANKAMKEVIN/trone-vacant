#!/usr/bin/env bash
# Le bot joue un parcours dans le vrai jeu, sans écran, à vitesse maximale (images fixes à 60/s).
# Usage : tools/bot.sh [parcours]   (défaut : salle_du_trone ; data/bot/<parcours>.json)
# Options du jeu en plus après le parcours : tools/bot.sh salle_du_trone_combat --depart=salle_du_trone_combat
# Délai : BOT_TIMEOUT=<secondes> (300 par défaut ; le chapitre 4 entier en demande plus).
set -euo pipefail
# macOS n'a pas « timeout » : « gtimeout » (coreutils) sinon, et sans l'un ni l'autre le parcours n'est pas borné.
LIMITE="$(command -v timeout || command -v gtimeout || true)"
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
ROUTE="${1:-salle_du_trone}"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
source tools/ci/bot_journal.sh
journal_init "3d-$ROUTE$(printf '%s' "${*:2}" | tr -c 'A-Za-z0-9' '_')"
set +e
${LIMITE:+"$LIMITE" "${BOT_TIMEOUT:-300}"} "$GODOT" --headless --audio-driver Dummy --fixed-fps 60 --path . -- "--bot=$ROUTE" "${@:2}" 2>&1 | tee "$LOG"
CODE=${PIPESTATUS[0]}
JOURNAL_CODE=$CODE
set -e
if grep -qE "SCRIPT ERROR|Parse Error|Failed to load script" "$LOG"; then
	journal_cause "erreur de script"
	echo "Erreur de script pendant le parcours" >&2
	exit 1
fi
grep -q "^BOT RÉUSSI" "$LOG" || { journal_cause "parcours non fini";  echo "Le bot n'a pas fini ($CODE)" >&2; exit 1; }
exit "$CODE"
