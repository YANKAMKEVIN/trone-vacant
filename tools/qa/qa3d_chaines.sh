#!/usr/bin/env bash
# QA 3D : joue les parcours des chapitres 2 à 14 avec captures (build/qa3d/<parcours>/).
cd "$(dirname "$0")/../.."
for p in "$@"; do
	godot --audio-driver Dummy --path . --resolution 1170x540 --disable-vsync -s tools/qa/qa3d_parcours.gd -- --bot=$p --depart=$p --vitesse=4 --max=45 --sortie=res://build/qa3d/$p > build/qa3d/$p.log 2>&1
	grep -E "BOT RÉUSSI|Parcours QA|SCRIPT ERROR" build/qa3d/$p.log | cut -c1-200 > build/qa3d/$p.resume
	/tmp/qvenv/bin/python tools/qa/planche.py build/qa3d/$p >/dev/null
done
echo FINI > build/qa3d/chaines.fini.$$
