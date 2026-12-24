#!/usr/bin/env python3
"""Allège les modèles sans changer une forme : normales et UV sur 16 bits, poids d'os sur 16 bits, numéros d'os sur 8 bits, indices sur 16.

    python3 tools/assets/quantifier_glb.py [--essai] fichier.glb…

Positions, animations et images restent telles quelles. Godot range de toute façon normales et poids sur 16 bits dans son format : le
fichier source est le seul à maigrir. Un nombre hors de portée (UV qui se répète, plus de 255 os) garde sa précision d'origine."""
import json
import os
import struct
import sys

import numpy as np

KINDS = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def read(body, views, a):
    """Tableau (nombre, largeur) d'un accesseur, entrelacé ou non."""
    v, kind, wide = views[a["bufferView"]], KINDS[a["componentType"]], WIDTH[a["type"]]
    start, tight = v.get("byteOffset", 0) + a.get("byteOffset", 0), np.dtype(kind).itemsize * wide
    pace = v.get("byteStride", tight)
    rows = np.lib.stride_tricks.as_strided(np.frombuffer(body, np.uint8, offset=start), (a["count"], tight), (pace, 1))
    return np.frombuffer(rows.tobytes(), kind).reshape(a["count"], wide)


def squeeze(role, a, data):
    """Rend (données, type, normalisé) ou None si l'accesseur garde sa forme."""
    kind = a["componentType"]
    if role == "NORMAL" and kind == 5126:
        return np.round(np.clip(data, -1, 1) * 32767).astype(np.int16), 5122, True
    if role.startswith("TEXCOORD") and kind == 5126 and data.size and data.min() >= 0 and data.max() <= 1:
        return np.round(data * 65535).astype(np.uint16), 5123, True
    if role.startswith("WEIGHTS") and kind == 5126:
        return np.round(np.clip(data, 0, 1) * 65535).astype(np.uint16), 5123, True
    if role.startswith("JOINTS") and kind == 5123 and data.max(initial=0) < 256:
        return data.astype(np.uint8), 5121, False
    if role == "indices" and kind == 5125 and data.max(initial=0) < 65535:
        return data.astype(np.uint16), 5123, False
    return None


def slim(path, dry=False):
    raw = open(path, "rb").read()
    size = struct.unpack("<I", raw[12:16])[0]
    doc, body = json.loads(raw[20:20 + size]), raw[28 + size:]
    if any("sparse" in a or "bufferView" not in a for a in doc.get("accessors", [])) or "EXT_meshopt_compression" in raw[:20 + size].decode("utf8", "ignore"):
        return 0
    roles = {}
    for mesh in doc.get("meshes", []):
        for part in mesh["primitives"]:
            for name, i in part["attributes"].items():
                roles[i] = name
            if "indices" in part:
                roles[part["indices"]] = "indices"
            for target in part.get("targets", []):
                roles.update({i: "forme" for i in target.values()})
    views, out, fresh = doc["bufferViews"], bytearray(), []

    def add(block, **more):
        fresh.append({"buffer": 0, "byteOffset": len(out), "byteLength": len(block), **more})
        out.extend(block + b"\0" * (-len(block) % 4))
        return len(fresh) - 1

    for i, a in enumerate(doc["accessors"]):
        role, data = roles.get(i, ""), read(body, views, a)
        small = squeeze(role, a, data)
        if small:
            data, a["componentType"], normal = small
            a.pop("min", None), a.pop("max", None)
            if normal:
                a["normalized"] = True
        more = {"target": 34963 if role == "indices" else 34962} if role and role != "forme" else {}
        tight = data.dtype.itemsize * data.shape[1]
        if role not in ("", "indices", "forme") and tight % 4:
            wide = tight + -tight % 4
            block = np.zeros((len(data), wide), np.uint8)
            block[:, :tight] = np.frombuffer(data.tobytes(), np.uint8).reshape(len(data), tight)
            data, more = block, {**more, "byteStride": wide}
        a["bufferView"] = add(data.tobytes(), **more)
        a.pop("byteOffset", None)
    for image in doc.get("images", []):
        if "bufferView" in image:
            v = views[image["bufferView"]]
            image["bufferView"] = add(body[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]])
    doc["bufferViews"], doc["buffers"] = fresh, [{"byteLength": len(out)}]
    if any(a["componentType"] == 5122 for a in doc["accessors"]):
        doc["extensionsUsed"] = sorted({*doc.get("extensionsUsed", []), "KHR_mesh_quantization"})
    head = json.dumps(doc, separators=(",", ":"), ensure_ascii=False).encode()
    head += b" " * (-len(head) % 4)
    total = 28 + len(head) + len(out)
    if total >= len(raw):
        return 0
    if not dry:
        with open(path, "wb") as f:
            f.write(struct.pack("<4sII", b"glTF", 2, total) + struct.pack("<I4s", len(head), b"JSON") + head + struct.pack("<I4s", len(out), b"BIN\0") + out)
    return len(raw) - total


if __name__ == "__main__":
    names = [n for n in sys.argv[1:] if n != "--essai"]
    gain = {n: slim(n, "--essai" in sys.argv) for n in names}
    print(f"{sum(gain.values()) / 1e6:.1f} Mo libérés sur {sum(1 for g in gain.values() if g)} modèles ({len(names)} lus)")
