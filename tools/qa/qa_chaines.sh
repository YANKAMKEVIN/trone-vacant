#!/usr/bin/env bash
# QA : joue en série les parcours 2D donnés, captures dans build/qa/<parcours>. Usage : qa_chaines.sh p1 p2 …
cd "$(dirname "$0")/../.."
for R in "$@"; do
  perl -e 'alarm 1500; exec @ARGV' godot --path . --resolution 1170x540 --disable-vsync -s tools/qa/qa_parcours.gd -- --bot=$R --vitesse=3 --max=110 --sortie=res://build/qa/$R > build/qa/$R.log 2>&1
done
