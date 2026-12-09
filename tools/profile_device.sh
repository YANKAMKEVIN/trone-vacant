#!/usr/bin/env bash
# Mesure la performance sur le téléphone branché (S24, A53 ou A17) : installe l'APK, lance la
# salle du trône avec --mesure-perf, puis récupère le résultat (ligne « PERF » du journal).
#
# Usage : tools/profile_device.sh [--apk build/trone-vacant-debug.apk] [--secondes 20]
#                                 [--graphismes haut|moyen|bas] [--climat <région>:<moment>]
# --climat mesure le banc d'essai du climat en plein air (au lieu de la salle du trône), par
# exemple --climat lacs_de_brume:jour (l'averse, le moment le plus chargé).
# Sans --graphismes, le niveau est celui que le jeu choisit pour ce modèle de téléphone.
# Le résultat est gardé dans build/perf/<modèle>-<niveau>.json.
set -euo pipefail
cd "$(dirname "$0")/.."
ADB="${ADB:-adb}"
PKG="dev.kevin.tronevacant"
APK="build/trone-vacant-debug.apk"; SECONDS_TO_MEASURE=20; TIER=""; CLIMATE=""
while [[ $# -gt 0 ]]; do
	case "$1" in
		--apk) APK="$2"; shift ;;
		--secondes) SECONDS_TO_MEASURE="$2"; shift ;;
		--graphismes) TIER="$2"; shift ;;
		--climat) CLIMATE="$2"; shift ;;
		*) echo "Option inconnue : $1" >&2; exit 2 ;;
	esac
	shift
done
[ -f "$APK" ] || tools/build_android.sh "$APK"
MODEL="$("$ADB" shell getprop ro.product.model | tr -d '\r')"
"$ADB" install -r "$APK" >/dev/null
ARGS="--depart=salle_du_trone --mesure-perf=$SECONDS_TO_MEASURE"
[ -n "$CLIMATE" ] && ARGS="--depart=banc_climat --climat=$CLIMATE --mesure-perf=$SECONDS_TO_MEASURE"
[ -n "$TIER" ] && ARGS="$ARGS --graphismes=$TIER"
# Options de lancement lues par l'APK debug seulement (core/boot/launch_options.gd).
echo "$ARGS" | "$ADB" shell "run-as $PKG sh -c 'mkdir -p files && cat > files/lancement.txt'"
"$ADB" logcat -c
"$ADB" shell am force-stop "$PKG"
"$ADB" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null
echo "Mesure sur $MODEL pendant $SECONDS_TO_MEASURE s…"
LINE=""
for _ in $(seq 1 $((SECONDS_TO_MEASURE + 40))); do
	LINE="$("$ADB" logcat -d -s godot:I | grep -m1 "PERF {" || true)"
	[ -n "$LINE" ] && break
	sleep 1
done
"$ADB" shell "run-as $PKG rm -f files/lancement.txt"
[ -n "$LINE" ] || { echo "Pas de mesure (voir adb logcat -s godot)" >&2; exit 1; }
JSON="${LINE#*PERF }"
mkdir -p build/perf
OUT="build/perf/$(echo "$MODEL" | tr ' ' '_')-$(echo "$JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin)["tier"])')${CLIMATE:+-${CLIMATE/:/-}}.json"
echo "$JSON" | python3 -m json.tool | tee "$OUT"
echo "$JSON" | python3 -c 'import json,sys; o=json.load(sys.stdin)["overruns"]; print("Budget tenu" if not o else "Hors budget : " + "; ".join(o)); sys.exit(1 if o else 0)'
