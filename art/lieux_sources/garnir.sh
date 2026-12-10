#!/usr/bin/env bash
# Télécharge les 8 objets ajoutés pour garnir les lieux (10 décembre) : objets/<nom>.glb, images/<nom>.png.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p objets images
while IFS=$'\t' read -r n u; do [ -n "$n" ] && curl -fsSL --retry 3 -o "objets/$n.glb" "$u" && echo "objets/$n.glb $(wc -c < objets/$n.glb)"; done < garnir_glb.tsv
while IFS=$'\t' read -r n u; do [ -n "$n" ] && curl -fsSL --retry 3 -o "images/$n.png" "$u" && echo "images/$n.png $(wc -c < images/$n.png)"; done < garnir_images.tsv
