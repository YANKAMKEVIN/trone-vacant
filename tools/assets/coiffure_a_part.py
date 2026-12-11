#!/usr/bin/env python3
"""Coiffure en pièce à part (docs/tech/peaux.md, « Pour le lot B3 » : décision de Kevin du 11 décembre).

Les modèles Meshy sortent d'un seul tenant : la coiffure est sculptée dans le corps. Ce script
la détache après coup, sans toucher au squelette ni aux animations :
1. il lit le GLB du jeu (sortie de glb_alleger.py) et le masque de peau du personnage
   (masque_peau.py : canal vert = cheveux) ;
2. un triangle est une graine de coiffure si le vert moyen sous ses trois coins et son centre
   dépasse SEUIL et si sa couleur est celle des cheveux (le masque compte aussi un bandeau clair
   ou des perles posés sur la tête : ils restent au corps) ;
3. la coiffure s'étend de proche en proche aux triangles voisins de même couleur (tresses
   longues qui tombent sur les épaules, hors de l'os de la tête), jamais sur la peau ni sous
   BAS (part de la hauteur) ;
4. ces triangles quittent le maillage du corps et forment un maillage « coiffure », porté par
   un nœud « Coiffure » qui suit la même peau (skin) que le corps.

Le jeu habille ce nœud du matériau des cheveux sur toute sa surface (SkinLook : masque vert
plein). Le script refuse un GLB qui a déjà sa coiffure.

Usage : tools/assets/coiffure_a_part.py assets/personnages/<id>/<id>.glb [--masque M.png] [--seuil 0.5]
"""
from __future__ import annotations

import argparse
import json
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from glb_alleger import accessor_array, read_glb  # noqa: E402
from masque_peau import srgb_vers_lab, texture  # noqa: E402

NODE_NAME = "Coiffure"
MESH_NAME = "coiffure"
# Vert moyen (0 à 1) au-delà duquel un triangle est de la coiffure [D].
SEUIL = 0.5
# Écart de couleur (ΔE) à la couleur des cheveux pour une graine, puis pour un voisin [D].
DELTA_GRAINE = 22.0
DELTA_VOISIN = 16.0
# Rouge du masque (peau) au-delà duquel un triangle n'est jamais de la coiffure [D].
PEAU = 0.4
# Hauteur (part de la taille) sous laquelle la coiffure ne descend pas [D].
BAS = 0.45


def sample(image: np.ndarray, uv: np.ndarray, tri: np.ndarray) -> np.ndarray:
    """Moyenne de [image] sous les trois coins et le centre de chaque triangle."""
    h, w = image.shape[:2]
    corners = uv[tri]  # (n, 3, 2)
    points = np.concatenate([corners, corners.mean(axis=1, keepdims=True)], axis=1)
    x = np.clip((points[..., 0] % 1.0) * w, 0, w - 1).astype(np.int64)
    y = np.clip((points[..., 1] % 1.0) * h, 0, h - 1).astype(np.int64)
    return image[y, x].mean(axis=1)


def neighbours(pos: np.ndarray, tri: np.ndarray) -> list[np.ndarray]:
    """Triangles qui partagent une arête (positions confondues, coutures de texture comprises)."""
    _, ids = np.unique(np.round(pos, 5), axis=0, return_inverse=True)
    t = ids.reshape(-1)[tri]
    edges: dict[tuple[int, int], list[int]] = {}
    for i, (a, b, c) in enumerate(t):
        for e in ((a, b), (b, c), (c, a)):
            edges.setdefault((min(e), max(e)), []).append(i)
    out: list[list[int]] = [[] for _ in range(len(tri))]
    for faces in edges.values():
        for f in faces:
            out[f].extend(g for g in faces if g != f)
    return [np.array(n, dtype=np.int64) for n in out]


def hair_triangles(pos: np.ndarray, uv: np.ndarray, tri: np.ndarray, mask: np.ndarray,
                   lab: np.ndarray, seuil: float) -> np.ndarray:
    """Triangles de la coiffure : graines vertes de couleur cheveux, puis voisins de même couleur."""
    green = sample(mask[..., 1], uv, tri)
    red = sample(mask[..., 0], uv, tri)
    color = sample(lab, uv, tri)
    height = pos[tri].mean(axis=1)[:, 1]
    floor = height.min() + BAS * (height.max() - height.min())
    candidate = green >= seuil
    if not candidate.any():
        return candidate
    reference = np.median(color[candidate], axis=0)
    delta = np.linalg.norm(color - reference, axis=1)
    hair = candidate & (delta <= DELTA_GRAINE)
    allowed = (red < PEAU) & (height >= floor) & (delta <= DELTA_VOISIN)
    near = neighbours(pos, tri)
    front = list(np.flatnonzero(hair))
    while front:
        face = front.pop()
        for other in near[face]:
            if not hair[other] and allowed[other]:
                hair[other] = True
                front.append(other)
    return hair


def _append(gltf: dict, blob: bytearray, arr: np.ndarray, kind: str, ctype: int, target: int) -> int:
    blob.extend(b"\0" * (-len(blob) % 4))
    raw = np.ascontiguousarray(arr).tobytes()
    gltf["bufferViews"].append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(raw),
                                "target": target})
    blob.extend(raw)
    acc = {"bufferView": len(gltf["bufferViews"]) - 1, "componentType": ctype,
           "count": len(arr), "type": kind}
    if kind == "VEC3" and ctype == 5126:
        acc["min"] = arr.min(axis=0).tolist()
        acc["max"] = arr.max(axis=0).tolist()
    gltf["accessors"].append(acc)
    return len(gltf["accessors"]) - 1


def _body_node(gltf: dict) -> int:
    for i, node in enumerate(gltf["nodes"]):
        if "mesh" in node and "skin" in node:
            return i
    raise SystemExit("aucun maillage riggé dans le GLB")


def _parent_of(gltf: dict, index: int) -> int | None:
    for i, node in enumerate(gltf["nodes"]):
        if index in node.get("children", []):
            return i
    return None


def split(gltf: dict, blob: bytes, mask: np.ndarray, seuil: float) -> tuple[dict, bytes, int, int]:
    """Détache la coiffure ; rend (gltf, tampon, triangles de la coiffure, triangles du corps)."""
    if any(n.get("name") == NODE_NAME for n in gltf["nodes"]):
        raise SystemExit("ce GLB a déjà sa coiffure")
    body = _body_node(gltf)
    prim = gltf["meshes"][gltf["nodes"][body]["mesh"]]["primitives"][0]
    attrs = prim["attributes"]
    uv = accessor_array(gltf, blob, attrs["TEXCOORD_0"]).astype(np.float32)
    pos = accessor_array(gltf, blob, attrs["POSITION"]).astype(np.float32)
    tri = accessor_array(gltf, blob, prim["indices"]).astype(np.int64).reshape(-1, 3)
    albedo = texture(gltf, blob).convert("RGB")
    small = albedo.resize((mask.shape[1], mask.shape[0]), Image.BILINEAR)
    lab = srgb_vers_lab(np.asarray(small, dtype=np.float64))
    hair = hair_triangles(pos, uv, tri, mask, lab, seuil)
    if not hair.any():
        raise SystemExit("aucun triangle de coiffure trouvé (masque sans vert ?)")
    out = bytearray(blob)
    keep = tri[~hair]
    prim["indices"] = _append(gltf, out, keep.reshape(-1).astype(np.uint32), "SCALAR", 5125, 34963)
    used, local = np.unique(tri[hair].reshape(-1), return_inverse=True)
    hair_attrs = {}
    for name, index in attrs.items():
        acc = gltf["accessors"][index]
        arr = accessor_array(gltf, blob, index)[used]
        hair_attrs[name] = _append(gltf, out, arr, acc["type"], acc["componentType"], 34962)
    hair_idx = _append(gltf, out, local.astype(np.uint32), "SCALAR", 5125, 34963)
    gltf["meshes"].append({"name": MESH_NAME, "primitives": [
        {"attributes": hair_attrs, "indices": hair_idx, "material": prim.get("material", 0)}]})
    node = {"name": NODE_NAME, "mesh": len(gltf["meshes"]) - 1, "skin": gltf["nodes"][body]["skin"]}
    gltf["nodes"].append(node)
    new_index = len(gltf["nodes"]) - 1
    parent = _parent_of(gltf, body)
    if parent is None:
        for scene in gltf["scenes"]:
            if body in scene["nodes"]:
                scene["nodes"].append(new_index)
    else:
        gltf["nodes"][parent]["children"].append(new_index)
    return gltf, bytes(out), int(hair.sum()), int(len(keep))


def write_glb(path: str, gltf: dict, blob: bytes) -> None:
    blob = blob + b"\0" * (-len(blob) % 4)
    gltf["buffers"] = [{"byteLength": len(blob)}]
    text = json.dumps(gltf, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    total = 12 + 8 + len(text) + 8 + len(blob)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total))
        f.write(struct.pack("<II", len(text), 0x4E4F534A) + text)
        f.write(struct.pack("<II", len(blob), 0x004E4942) + blob)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("glb")
    parser.add_argument("--masque", help="masque de peau (défaut : <id>_peau.png à côté du GLB)")
    parser.add_argument("--seuil", type=float, default=SEUIL)
    args = parser.parse_args()
    glb = Path(args.glb)
    mask = Path(args.masque) if args.masque else glb.with_name(glb.stem + "_peau.png")
    rgb = np.asarray(Image.open(mask).convert("RGB"), dtype=np.float32) / 255.0
    gltf, blob = read_glb(str(glb))
    gltf, blob, hair, body = split(gltf, blob, rgb, args.seuil)
    write_glb(str(glb), gltf, blob)
    print(json.dumps({"glb": str(glb), "coiffure": hair, "corps": body}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
