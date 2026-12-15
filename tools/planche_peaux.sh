#!/usr/bin/env bash
# Diagnostic temporaire (sera retiré) : ouvre l'École sous plusieurs variantes.
cd "$(dirname "$0")/.."
"${GODOT:-godot}" --headless --path . --import >/dev/null 2>&1 || true
for v in tout sans_lumiere_cuite sans_pics sans_salle_haute sans_rosace; do
	echo "=== $v"
	timeout 150 xvfb-run -a -s "-screen 0 1280x1024x24" "${GODOT:-godot}" --path . --audio-driver Dummy \
		--resolution 640x800 -s tools/capture/diag_ecole.gd -- "$v" 2>&1 | grep -E "DIAG|ERROR" | head -20
	echo "code ${PIPESTATUS[0]}"
done
exit 1
