#!/usr/bin/env bash
# Mesure la fluidité du Trône vacant 2D sur le téléphone branché, pendant que le bot joue.
# Usage : tools/mesure_2d.sh <numéro de série> [parcours] [secondes] [haut|moyen|bas]
# L'appli mesurée est une copie à part (dev.kevin.tronevacant2d.mesure) : l'appli de Kevin et sa
# partie ne sont jamais touchées. Téléphone déverrouillé et libre.
# Résultat : une ligne par lieu dans build/perf/2d-<modèle>-<parcours>-<niveau>.txt
set -euo pipefail
cd "$(dirname "$0")/.."
SERIAL="$1"; ROUTE="${2:-prologue}"; SECS="${3:-120}"; TIER="${4:-}"
PKG="dev.kevin.tronevacant2d.mesure"; APK="build/trone-2d-mesure.apk"
A=(adb -s "$SERIAL")
if [ ! -f "$APK" ]; then
	trap 'git checkout -- export_presets.cfg' EXIT
	sed -i.bak -e 's/"dev\.kevin\.tronevacant2d"/"dev.kevin.tronevacant2d.mesure"/' export_presets.cfg
	mv export_presets.cfg.bak build/export_presets.bak
	PRESET="Android 2D" tools/build_android.sh "$APK"
fi
MODEL="$("${A[@]}" shell getprop ro.product.model | tr -d '\r')"
"${A[@]}" install -r "$APK" >/dev/null
echo "--bot=$ROUTE --mesure-perf=$SECS ${TIER:+--graphismes=$TIER}" \
	| "${A[@]}" shell "run-as $PKG sh -c 'mkdir -p files && cat > files/lancement.txt'"
"${A[@]}" logcat -c
"${A[@]}" shell am force-stop "$PKG"
"${A[@]}" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null
mkdir -p build/perf
OUT="build/perf/2d-$MODEL-$ROUTE${TIER:+-$TIER}.txt"
for _ in $(seq 1 $((SECS + 40))); do
	"${A[@]}" logcat -d -s godot:I | grep -q "PERF2D FIN" && break
	sleep 1
done
"${A[@]}" logcat -d -s godot:I | sed -n 's/.*PERF2D //p' | tee "$OUT"
"${A[@]}" shell am force-stop "$PKG"
grep -q FIN "$OUT" || { echo "Pas de mesure complète (adb logcat -s godot)" >&2; exit 1; }
