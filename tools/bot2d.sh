#!/usr/bin/env bash
# Le bot du Trône vacant 2D (game/deux_d/bot_2d.gd) joue un parcours dans le vrai jeu 2D, sans écran, à vitesse maximale (images fixes à 60/s).
# Usage : tools/bot2d.sh [parcours]   (défaut : prologue_appartements ; data/deux_d/bot/<parcours>.json)
# Délai : BOT_TIMEOUT=<secondes> (300 par défaut ; le chapitre 4 entier en demande plus).
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
ROUTE="${1:-prologue_appartements}"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
set +e
timeout "${BOT_TIMEOUT:-300}" "$GODOT" --headless --fixed-fps 60 --path . res://game/deux_d/boot_2d.tscn -- "--bot=$ROUTE" "${@:2}" 2>&1 | tee "$LOG"
CODE=${PIPESTATUS[0]}
set -e
if grep -qE "SCRIPT ERROR|Parse Error|Failed to load script" "$LOG"; then
	echo "Erreur de script pendant le parcours" >&2
	exit 1
fi
grep -q "^BOT RÉUSSI" "$LOG" || { echo "Le bot n'a pas fini ($CODE)" >&2; exit 1; }
exit "$CODE"
