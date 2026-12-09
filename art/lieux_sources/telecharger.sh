#!/usr/bin/env bash
# Télécharge les sources de l'art des lieux du prologue (liens Kling et Higgsfield valables
# 24 h, le 9 décembre) dans ce dossier : objets/<nom>.glb, images/<nom>.png, textures/<nom>.png.
# À lancer depuis une machine qui joint ces hôtes (le conteneur de Claude ne le peut pas).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p objets images textures
fetch() { # liste dossier extension
	while IFS=$'\t' read -r name url; do
		[ -z "$name" ] && continue
		curl -fsSL --retry 3 -o "$2/$name.$3" "$url"
		echo "$2/$name.$3 : $(wc -c < "$2/$name.$3") octets"
	done < "$1"
}
fetch objets_glb.tsv objets glb
fetch objets_images.tsv images png
fetch textures.tsv textures png
