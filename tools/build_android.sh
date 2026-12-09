#!/usr/bin/env bash
# Exporte l'APK debug (arm64). Usage : tools/build_android.sh [sortie.apk]
#
# Signature : la clé de débogage du dépôt (tools/android/debug.keystore, mot de passe public
# « android », comme la clé de débogage standard d'Android). La même clé signe les APK de la CI
# et ceux du Mac : un APK plus récent s'installe donc toujours PAR-DESSUS l'ancien, sans
# désinstaller, et la sauvegarde reste sur le téléphone. La clé de publication (Play Store) sera
# différente et gardée hors du dépôt (phase 5).
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
APK="${1:-build/trone-vacant-debug.apk}"
mkdir -p "$(dirname "$APK")"
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="$PWD/tools/android/debug.keystore"
export GODOT_ANDROID_KEYSTORE_DEBUG_USER="androiddebugkey"
export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD="android"
python3 tools/version.py check
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
"$GODOT" --headless --path . --export-debug "Android" "$APK" 2>&1 | tee "$LOG" | grep -E "ERROR|WARNING|rror" || true
if [ ! -s "$APK" ]; then
	echo "Export Android échoué :" >&2
	tail -40 "$LOG" >&2
	exit 1
fi
echo "APK : $APK ($(du -h "$APK" | cut -f1))"
