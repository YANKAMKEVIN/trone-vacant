#!/usr/bin/env bash
# Le bot du Trône vacant 2D (game/deux_d/bot_2d.gd) joue un parcours dans le vrai jeu 2D, sans écran, à vitesse maximale (images fixes à 60/s).
# Usage : tools/bot2d.sh [parcours]   (défaut : prologue ; data/deux_d/bot/<parcours>.json)
# Délai : BOT_TIMEOUT=<secondes> (300 par défaut ; le chapitre 4 entier en demande plus).
set -euo pipefail
# macOS n'a pas « timeout » : « gtimeout » (coreutils) sinon, et sans l'un ni l'autre le parcours n'est pas borné.
LIMITE="$(command -v timeout || command -v gtimeout || true)"
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
ROUTE="${1:-prologue}"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
source tools/ci/bot_journal.sh
journal_init "2d-$ROUTE$(printf '%s' "${*:2}" | tr -c 'A-Za-z0-9' '_')"
set +e
${LIMITE:+"$LIMITE" "${BOT_TIMEOUT:-300}"} "$GODOT" --headless --fixed-fps 60 --path . res://game/deux_d/boot_2d.tscn -- "--bot=$ROUTE" "${@:2}" 2>&1 | tee "$LOG"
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
