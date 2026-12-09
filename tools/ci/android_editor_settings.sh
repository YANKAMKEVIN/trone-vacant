#!/usr/bin/env bash
# Réglages de l'éditeur Godot pour l'export Android en CI : chemins du SDK et du JDK.
# Usage : tools/ci/android_editor_settings.sh <android_sdk> <java_home>
set -euo pipefail
SDK="${1:?chemin du SDK Android}"
JDK="${2:?chemin du JDK}"
DIR="$HOME/.config/godot"
mkdir -p "$DIR"
for name in editor_settings-4.tres editor_settings-4.7.tres; do
	cat > "$DIR/$name" <<SETTINGS
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "$SDK"
export/android/java_sdk_path = "$JDK"
SETTINGS
done
ls "$SDK/build-tools" | tail -3
