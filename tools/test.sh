#!/usr/bin/env bash
# Lance les tests GUT en headless.
#   tools/test.sh                  suite complète (avant une fusion)
#   tools/test.sh -f save,bot      fichiers de test dont le nom contient un des motifs
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
SELECT=("-gdir=res://tests" "-ginclude_subdirs")
if [ "${1:-}" = "-f" ]; then
	IFS=',' read -ra PATTERNS <<< "${2:?Usage : tools/test.sh -f motif[,motif…]}"
	FILES=()
	for p in "${PATTERNS[@]}"; do
		while IFS= read -r f; do FILES+=("res://$f"); done < <(find tests -name "test_*${p}*.gd" | sort)
	done
	[ ${#FILES[@]} -gt 0 ] || { echo "Aucun test pour ${2}"; exit 1; }
	SELECT=("-gtest=$(IFS=,; echo "${FILES[*]}")")
fi
"$GODOT" --headless --audio-driver Dummy --path . --import >/dev/null 2>&1 || true
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
REPORT="${JUNIT:-build/junit.xml}"
mkdir -p "$(dirname "$REPORT")"
set +e
"$GODOT" --headless --audio-driver Dummy --path . -s addons/gut/gut_cmdln.gd -gconfig= "${SELECT[@]}" \
	-gjunit_xml_file="$REPORT" -gexit -glog=1 > >(tee "$LOG") 2>&1 &
PID=$!
# Vu une fois le 23/12 : tous les tests passés, puis Godot figé en se fermant jusqu'à la limite de la CI. Le bilan
# écrit, il a 90 s pour partir ; ensuite on l'arrête et c'est le bilan qui décide.
STUCK=0
while kill -0 "$PID" 2>/dev/null; do
	if grep -q "Passing Tests" "$LOG"; then STUCK=$((STUCK + 1)); fi
	if [ "$STUCK" -ge "${EXIT_GRACE:-90}" ]; then
		echo "Godot figé à la fermeture : arrêté, le bilan des tests fait foi" | tee -a "$LOG"
		kill -9 "$PID"
		break
	fi
	sleep 1
done
wait "$PID"
CODE=$?
if [ "$STUCK" -ge "${EXIT_GRACE:-90}" ]; then grep -q "Failing Tests" "$LOG" && CODE=1 || CODE=0; fi
set -e
if grep -qE "Parse Error|Ignoring script|Failed to load script|SCRIPT ERROR" "$LOG"; then
	echo "Erreur de script dans les tests" >&2
	exit 1
fi
exit "$CODE"
