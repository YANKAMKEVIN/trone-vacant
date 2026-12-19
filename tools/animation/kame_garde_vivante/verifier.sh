#!/usr/bin/env bash
# Contrôle Godot headless (audio Dummy) du GLB candidat dans un projet minimal isolé.
# Usage : verifier.sh <candidat.glb> <sortie.json>
set -euo pipefail
R="$(cd "$(dirname "$0")/../../.." && pwd)"
G="$(mktemp -d)"
printf 'config_version=5\n[application]\nconfig/name="verif_gardes"\n' > "$G/project.godot"
cp "$R/tools/animation/kame_garde_vivante/verifier_godot.gd" "$G/"
godot --headless --audio-driver Dummy --path "$G" -s verifier_godot.gd -- "$(cd "$(dirname "$1")" && pwd)/$(basename "$1")" \
	"$R/assets/personnages/kame/kame.glb" "$R/assets/personnages/kame/kame_lance.glb" \
	"$R/tools/animation/kame_lance/prises.json" "$R/tools/animation/kame_garde_vivante/gardes.json" "$2" 2>&1 | grep -E "VERIF|ERROR|SCRIPT" || true
rm -rf "$G"
