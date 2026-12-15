#!/usr/bin/env bash
# Diagnostic temporaire (sera retiré) : la planche entière sous plusieurs variantes.
cd "$(dirname "$0")/.."
"${GODOT:-godot}" --headless --path . --import >/dev/null 2>&1 || true
for v in tout ecole_dabord sans_lumiere_cuite sans_pics; do
	echo "=== $v"
	DIAG="$v" timeout 420 xvfb-run -a -s "-screen 0 1280x1024x24" "${GODOT:-godot}" --path . --audio-driver Dummy \
		--resolution 640x800 -s tools/capture/planche_peaux.gd 2>&1 |
		grep --line-buffered -E "ouvert|image|kame|tidiane|ERROR|Planche"
	echo "code ${PIPESTATUS[0]}"
done
exit 1
