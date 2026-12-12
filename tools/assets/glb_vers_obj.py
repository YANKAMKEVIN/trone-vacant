#!/usr/bin/env python3
"""Prépare un modèle généré (GLB à un maillage texturé, Meshy ou Tripo) pour l'auto-rigging de
Mixamo : OBJ + MTL + texture JPEG, réunis dans un ZIP à envoyer sur mixamo.com.

Le modèle est posé debout, pieds à y = 0, centré en x et z, à la hauteur demandée (mètres) :
Mixamo garde l'échelle, et le GLB final du jeu a ainsi directement la bonne taille.

Usage : tools/assets/glb_vers_obj.py MODELE.glb SORTIE.zip HAUTEUR_M
"""
from __future__ import annotations

import io
import json
import struct
import sys
import zipfile

import numpy as np
from PIL import Image

TYPES = {5126: np.float32, 5125: np.uint32, 5123: np.uint16, 5121: np.uint8}
SIZES = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def read(path: str) -> tuple[dict, bytes]:
    blob = open(path, "rb").read()
    length = struct.unpack("<I", blob[12:16])[0]
    gltf = json.loads(blob[20:20 + length])
    rest = blob[20 + length:]
    return gltf, rest[8:8 + struct.unpack("<I", rest[:4])[0]]


def accessor(gltf: dict, binary: bytes, index: int) -> np.ndarray:
    acc = gltf["accessors"][index]
    view = gltf["bufferViews"][acc["bufferView"]]
    dtype = TYPES[acc["componentType"]]
    n = SIZES[acc["type"]]
    start = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
    stride = view.get("byteStride", 0)
    item = np.dtype(dtype).itemsize * n
    if stride and stride != item:
        raw = np.frombuffer(binary, np.uint8, stride * acc["count"], start).reshape(-1, stride)
        return raw[:, :item].copy().view(dtype).reshape(acc["count"], n)
    return np.frombuffer(binary, dtype, acc["count"] * n, start).reshape(acc["count"], n)


def convert(src: str, out: str, height: float) -> None:
    gltf, binary = read(src)
    positions, uvs, faces, offset = [], [], [], 0
    for mesh in gltf["meshes"]:
        for prim in mesh["primitives"]:
            pos = accessor(gltf, binary, prim["attributes"]["POSITION"]).astype(float)
            uv = accessor(gltf, binary, prim["attributes"]["TEXCOORD_0"]).astype(float)
            idx = accessor(gltf, binary, prim["indices"]).reshape(-1, 3).astype(int)
            positions.append(pos)
            uvs.append(uv)
            faces.append(idx + offset)
            offset += len(pos)
    pos = np.concatenate(positions)
    uv = np.concatenate(uvs)
    tri = np.concatenate(faces)
    low, high = pos.min(axis=0), pos.max(axis=0)
    scale = height / (high[1] - low[1])
    pos = (pos - [(low[0] + high[0]) / 2, low[1], (low[2] + high[2]) / 2]) * scale
    # Sommets soudés par position (les UV gardent leurs indices propres) : un maillage en
    # triangles séparés (TRELLIS) fait échouer l'auto-rigger de Mixamo sans message.
    pos, vert = np.unique(np.round(pos, 5), axis=0, return_inverse=True)
    vert = vert.reshape(-1)
    image = gltf["images"][0]
    view = gltf["bufferViews"][image["bufferView"]]
    start = view.get("byteOffset", 0)
    texture = Image.open(io.BytesIO(binary[start:start + view["byteLength"]])).convert("RGB")
    jpeg = io.BytesIO()
    texture.save(jpeg, "JPEG", quality=92)
    lines = ["mtllib modele.mtl", "usemtl peau"]
    lines += [f"v {x:.5f} {y:.5f} {z:.5f}" for x, y, z in pos]
    lines += [f"vt {u:.5f} {1 - v:.5f}" for u, v in uv]
    lines += [f"f {vert[a] + 1}/{a + 1} {vert[b] + 1}/{b + 1} {vert[c] + 1}/{c + 1}"
              for a, b, c in tri]
    mtl = "newmtl peau\nKa 1 1 1\nKd 1 1 1\nKs 0 0 0\nmap_Kd modele.jpg\n"
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("modele.obj", "\n".join(lines) + "\n")
        z.writestr("modele.mtl", mtl)
        z.writestr("modele.jpg", jpeg.getvalue())
    print(f"{out} : {len(pos)} sommets soudés, {len(tri)} triangles, {height} m, texture {texture.size}")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit(__doc__)
    convert(sys.argv[1], sys.argv[2], float(sys.argv[3]))
