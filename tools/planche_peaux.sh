#!/usr/bin/env bash
# Planche de contrôle des peaux (docs/tech/peaux.md) : rend chaque héros dans les quatre
# ambiances avec un vrai rendu (Vulkan logiciel lavapipe sous Xvfb, sans carte graphique),
# mesure la peau et échoue si un héros sort de la charte.
# Résultat : build/planche_peaux/ (planche.png, masques.png, mesures.json).
# Usage : tools/planche_peaux.sh [--sans-charte]
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
set +e
timeout "${PLANCHE_TIMEOUT:-900}" xvfb-run -a -s "-screen 0 1280x1024x24" \
	"$GODOT" --path . --audio-driver Dummy --resolution 640x800 \
	-s tools/capture/planche_peaux.gd -- "$@" 2>&1 | tee "$LOG"
CODE=${PIPESTATUS[0]}
set -e
if grep -qE "SCRIPT ERROR|SHADER ERROR|Parse Error" "$LOG"; then
	echo "Erreur de script ou de shader pendant la planche" >&2
	exit 1
fi
exit "$CODE"
