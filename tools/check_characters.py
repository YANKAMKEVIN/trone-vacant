#!/usr/bin/env python3
"""Budget des personnages (`data/personnages/`) : chaque modèle listé dans `modeles.json` existe,
tient dans le budget de sa classe (`budget.json` : triangles, côté des textures, nombre d'os),
porte un squelette Mixamo (ou, avec `"squelette": "quadrupede"`, le squelette `bete_*` de
`tools/assets/quadrupede_rig.py`, ou avec `"squelette": "chaine"` la chaîne `chaine_*` de
`tools/assets/chaine_rig.py`, ou avec `"squelette": "ailes"` les os `aile_*` de
`tools/assets/ailes_rig.py`) et les animations que ses `clips` nomment. Le visage HD en pièce
à part (maillage et image « visage », `tools/assets/visage/visage_hd.py`, lot B3) a son propre
budget (`visage` de la classe) ; une classe sans `visage` le refuse. La coiffure HD en mèches
(maillage « coiffure », images « coiffure* », `tools/assets/coiffure/coiffure_hd.py`) a le sien
(`coiffure` de la classe) ; dans une classe sans `coiffure`, elle compte avec le corps.
Version détaillée `<id>_haut.glb` posée à côté (niveau de graphismes haut, S23 à S25) : budget
`haut` de la classe, mêmes os et mêmes animations que la version légère.

Usage : tools/check_characters.py
"""
from __future__ import annotations

import json
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data", "personnages")
# Nom du maillage et de l'image du visage HD (tools/assets/visage/visage_hd.py).
FACE = "visage"
# Nom du maillage et préfixe des images de la coiffure HD (tools/assets/coiffure/coiffure_hd.py).
HAIR = "coiffure"
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check_budget import image_size  # noqa: E402


def read_glb(path: str) -> tuple[dict, bytes]:
    with open(path, "rb") as f:
        blob = f.read()
    magic, _, _ = struct.unpack("<4sII", blob[:12])
    if magic != b"glTF":
        raise ValueError("pas un GLB")
    length = struct.unpack("<I", blob[12:16])[0]
    gltf = json.loads(blob[20:20 + length])
    rest = blob[20 + length:]
    binary = rest[8:8 + struct.unpack("<I", rest[:4])[0]] if len(rest) >= 8 else b""
    return gltf, binary


def stats(path: str) -> dict:
    gltf, binary = read_glb(path)
    triangles = 0
    face_triangles = 0
    hair_triangles = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh["primitives"]:
            if "indices" in prim:
                count = gltf["accessors"][prim["indices"]]["count"] // 3
            else:
                count = gltf["accessors"][prim["attributes"]["POSITION"]]["count"] // 3
            if mesh.get("name") == FACE:
                face_triangles += count
            elif mesh.get("name") == HAIR:
                hair_triangles += count
            else:
                triangles += count
    textures = []
    face_textures = []
    hair_textures = []
    for image in gltf.get("images", []):
        dims = None
        if "bufferView" in image:
            view = gltf["bufferViews"][image["bufferView"]]
            start = view.get("byteOffset", 0)
            data = binary[start:start + view["byteLength"]]
            dims = _dims(data)
        elif "uri" in image and not image["uri"].startswith("data:"):
            dims = image_size(os.path.join(os.path.dirname(path), image["uri"]))
        name = image.get("name", "")
        (face_textures if name == FACE else hair_textures if name.startswith(HAIR)
         else textures).append(dims)
    skins = gltf.get("skins", [])
    joints = [gltf["nodes"][j].get("name", "") for j in skins[0]["joints"]] if skins else []
    return {
        "triangles": triangles,
        "textures": [t for t in textures if t],
        "visage_triangles": face_triangles,
        "visage_textures": [t for t in face_textures if t],
        "coiffure_triangles": hair_triangles,
        "coiffure_textures": [t for t in hair_textures if t],
        "joints": joints,
        "animations": {a.get("name", "") for a in gltf.get("animations", [])},
    }


def _dims(data: bytes) -> tuple[int, int] | None:
    import tempfile
    with tempfile.NamedTemporaryFile(delete=False) as f:
        f.write(data[:65536])
        name = f.name
    try:
        return image_size(name)
    finally:
        os.unlink(name)


HIGH_SUFFIX = "_haut"  # version détaillée posée à côté (core/graphics/model_variants.gd)


def high_path(path: str) -> str:
    base, ext = os.path.splitext(path)
    return base + HIGH_SUFFIX + ext


def high_budget(cls: dict) -> dict:
    """Budget de la version `_haut` : `haut` de la classe par-dessus la classe (visage et coiffure
    gardés), ou la classe telle quelle si elle n'a pas de `haut`."""
    return {**cls, **cls.get("haut", {})}


def check_budget(ident: str, s: dict, cls: dict, label: str, errors: list[str]) -> None:
    hair = cls.get("coiffure")
    if hair is None:
        s["triangles"] += s["coiffure_triangles"]
        s["textures"] += s["coiffure_textures"]
    else:
        if s["coiffure_triangles"] > hair["triangles"]:
            errors.append(f"{ident} : coiffure de {s['coiffure_triangles']} triangles > {hair['triangles']}")
        for w, h in s["coiffure_textures"]:
            if max(w, h) > hair["texture_px"]:
                errors.append(f"{ident} : texture de la coiffure {w}×{h} > {hair['texture_px']} px")
    if s["triangles"] > cls["triangles"]:
        errors.append(f"{ident} : {s['triangles']} triangles > {cls['triangles']} ({label})")
    for w, h in s["textures"]:
        if max(w, h) > cls["texture_px"]:
            errors.append(f"{ident} : texture {w}×{h} > {cls['texture_px']} px")
    face = cls.get("visage", {"triangles": 0, "texture_px": 0})
    if s["visage_triangles"] > face["triangles"]:
        errors.append(f"{ident} : visage de {s['visage_triangles']} triangles > {face['triangles']}")
    for w, h in s["visage_textures"]:
        if max(w, h) > face["texture_px"]:
            errors.append(f"{ident} : texture du visage {w}×{h} > {face['texture_px']} px")
    if len(s["joints"]) > cls["os"]:
        errors.append(f"{ident} : {len(s['joints'])} os > {cls['os']}")


def check_rig(ident: str, s: dict, entry: dict, errors: list[str]) -> None:
    if entry.get("squelette") == "quadrupede":
        if not any(j.startswith("bete_") for j in s["joints"]):
            errors.append(f"{ident} : pas de squelette de quadrupède (bete_*)")
    elif entry.get("squelette") == "chaine":
        if not any(j.startswith("chaine_") for j in s["joints"]):
            errors.append(f"{ident} : pas de squelette en chaîne (chaine_*)")
    elif entry.get("squelette") == "ailes":
        if not {"aile_racine", "aile_g_0", "aile_d_0"} <= set(s["joints"]):
            errors.append(f"{ident} : pas de squelette ailé (aile_racine, aile_g_0, aile_d_0)")
    elif not any(j.startswith("mixamorig") for j in s["joints"]):
        errors.append(f"{ident} : pas de squelette Mixamo")
    for usage, clip in entry.get("clips", {}).items():
        if clip not in s["animations"]:
            errors.append(f"{ident} : animation {clip!r} ({usage}) absente du GLB")


def check_high(ident: str, path: str, entry: dict, cls: dict, light: dict,
               errors: list[str]) -> str | None:
    """Version détaillée `<id>_haut.glb` (niveau haut, S23 à S25) : budget `haut` de la classe,
    mêmes os que la version légère (les clips reciblés et les gestes de combat servent aux deux)."""
    high = high_path(path)
    if not os.path.isfile(high):
        return None
    tag = f"{ident} (haut)"
    s = stats(high)
    check_budget(tag, s, high_budget(cls), f"{entry['classe']}.haut", errors)
    check_rig(tag, s, entry, errors)
    if set(s["joints"]) != set(light["joints"]):
        errors.append(f"{tag} : os différents de la version légère")
    return (f"{tag} : {s['triangles']} triangles, visage {s['visage_triangles']}, "
            f"coiffure {s['coiffure_triangles']}, textures {s['textures']}")


def check(errors: list[str]) -> list[str]:
    with open(os.path.join(DATA, "budget.json"), encoding="utf-8") as f:
        budget = json.load(f)
    with open(os.path.join(DATA, "modeles.json"), encoding="utf-8") as f:
        models = json.load(f)
    lines = []
    for ident, entry in models.items():
        if ident.startswith("_"):
            continue
        cls = budget["classes"].get(entry.get("classe"))
        if cls is None:
            errors.append(f"{ident} : classe inconnue {entry.get('classe')!r}")
            continue
        path = os.path.join(ROOT, entry["model"].removeprefix("res://"))
        if not os.path.isfile(path):
            errors.append(f"{ident} : modèle absent ({entry['model']})")
            continue
        s = stats(path)
        check_budget(ident, s, cls, entry["classe"], errors)
        check_rig(ident, s, entry, errors)
        if "idle" not in entry.get("clips", {}):
            errors.append(f"{ident} : clip idle manquant dans modeles.json")
        if s["coiffure_triangles"] and cls.get("coiffure") is not None:
            lines.append(f"{ident} : coiffure {s['coiffure_triangles']} triangles, {s['coiffure_textures']}")
        if s["visage_triangles"]:
            lines.append(f"{ident} : visage {s['visage_triangles']} triangles, {s['visage_textures']}")
        lines.append(f"{ident} : {s['triangles']} triangles, {len(s['joints'])} os, "
                     f"textures {s['textures']}, animations {sorted(s['animations'])}")
        high = check_high(ident, path, entry, cls, s, errors)
        if high:
            lines.append(high)
    return lines


def main() -> int:
    errors: list[str] = []
    lines = check(errors)
    for line in lines:
        print(line)
    for error in errors:
        print(error, file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
