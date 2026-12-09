#!/usr/bin/env python3
"""Fabrique `assets/personnages/kame/kame.glb` depuis le glTF de la démo (maillage de Kamé
rigué par Mixamo + trois animations fusionnées : repos, marche, course).

Ce que le script change, et seulement cela :
- JSON à tampon en base64 → GLB binaire (plus léger, lu directement par Godot) ;
- matériau « peau » mat (métal 0, rugosité 0,8) : la peinture du modèle porte la lumière,
  pas un reflet plastique (vision.md : « Interdits : effet plastique ») ;
- les animations gardent leur nom ; elles sont en place (les hanches ne se déplacent pas).

Usage : tools/assets/kame_glb.py <kame_mixamo.json> [sortie.glb]
Source actuelle : dossier du projet, trone-vacant/demo/kame_mixamo.json (outils/3d/fusion.py).
"""
from __future__ import annotations

import base64
import json
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEFAULT_OUT = os.path.join(ROOT, "assets", "personnages", "kame", "kame.glb")
ANIMATIONS = {"repos", "marche", "course"}


def convert(source: str, out: str) -> None:
    with open(source, encoding="utf-8") as f:
        gltf = json.load(f)
    names = {a["name"] for a in gltf.get("animations", [])}
    if names != ANIMATIONS:
        raise SystemExit(f"animations attendues {sorted(ANIMATIONS)}, trouvées {sorted(names)}")
    if len(gltf["buffers"]) != 1:
        raise SystemExit("un seul tampon attendu")
    uri = gltf["buffers"][0].pop("uri")
    blob = base64.b64decode(uri.split(",", 1)[1])
    gltf["buffers"][0]["byteLength"] = len(blob)
    for material in gltf.get("materials", []):
        pbr = material.setdefault("pbrMetallicRoughness", {})
        pbr["metallicFactor"] = 0.0
        pbr["roughnessFactor"] = 0.8
        material.pop("extras", None)
    gltf["asset"]["generator"] = "Le Trône vacant, tools/assets/kame_glb.py (source : " + \
        gltf["asset"].get("generator", "?") + ")"
    text = json.dumps(gltf, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    text += b" " * (-len(text) % 4)
    blob += b"\0" * (-len(blob) % 4)
    total = 12 + 8 + len(text) + 8 + len(blob)
    with open(out, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total))
        f.write(struct.pack("<I4s", len(text), b"JSON") + text)
        f.write(struct.pack("<I4s", len(blob), b"BIN\0") + blob)
    print(f"{out} : {total / 1e6:.1f} Mo, animations {sorted(names)}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    convert(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else DEFAULT_OUT)
