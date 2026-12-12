#!/usr/bin/env bash
# Allège les cartes de lumière cuite données (.lmbake), ou toutes celles de assets/lumiere/ :
# texels non lus à zéro, mantisse arrondie, tranches inutiles ôtées, EXR en ZIP
# (tools/lumiere/alleger.py, docs/tech/lumiere.md). Sans effet visible ; sans danger relancé.
# Usage : tools/lumiere/alleger.sh [res://assets/lumiere/<lieu>/<x>.lmbake …]
set -euo pipefail
cd "$(dirname "$0")/../.."
GODOT="${GODOT:-godot}"
if [ "$#" -eq 0 ]; then
	set -- $(find assets/lumiere -name '*.lmbake' | sort | sed 's|^|res://|')
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
for bake in "$@"; do
	rel="${bake#res://}"
	exr="${rel%.lmbake}.exr"
	import="$exr.import"
	[ -f "$exr" ] && [ -f "$import" ] || { echo "Carte manquante : $exr" >&2; exit 1; }
	tranches="$(sed -n 's/^slices\/vertical=//p' "$import")"
	"$GODOT" --headless --path . -s tools/lumiere/cartes_utilisees.gd -- \
		"$bake" "res://$exr" "$TMP/u.json" "$TMP/t.raw" >/dev/null 2>&1
	[ -s "$TMP/u.json" ] || { echo "Lecture impossible : $bake" >&2; exit 1; }
	avant=$(wc -c <"$exr")
	gardees="$(python3 tools/lumiere/alleger.py "$TMP/u.json" "$TMP/t.raw" "$tranches" "$TMP/c.exr")"
	mv "$TMP/c.exr" "$exr"
	sed -i.bak "s/^slices\/vertical=.*/slices\/vertical=$gardees/" "$import" && rm -f "$import.bak"
	rm -f "$TMP/u.json"
	echo "$exr : $((avant / 1024)) Ko → $(($(wc -c <"$exr") / 1024)) Ko ($tranches → $gardees tranches)"
done
