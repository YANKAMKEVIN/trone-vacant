"""Allège un .glb sans changer sa forme : couleurs sur 8 bits et UV sur 16 bits au lieu de 16 et 32.

    python3 tools/blender/alleger_glb.py fichier.glb…      # appelé aussi par jeu_savanes.py après chaque export"""
import json
import struct
import sys

import numpy as np

KINDS = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def slim(path):
    raw = open(path, "rb").read()
    size = struct.unpack("<I", raw[12:16])[0]
    doc, body = json.loads(raw[20:20 + size]), raw[28 + size:]
    colors, uvs = set(), set()
    for mesh in doc.get("meshes", []):
        for part in mesh["primitives"]:
            colors |= {a for k, a in part["attributes"].items() if k.startswith("COLOR")}
            uvs |= {a for k, a in part["attributes"].items() if k.startswith("TEXCOORD")}
    if any("byteStride" in v for v in doc["bufferViews"]) or doc.get("images"):
        return
    out, views = b"", []
    for i, a in enumerate(doc["accessors"]):
        v = doc["bufferViews"][a["bufferView"]]
        start = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        data = np.frombuffer(body, KINDS[a["componentType"]], a["count"] * WIDTH[a["type"]], start)
        if i in colors and a["componentType"] == 5123:
            data, a["componentType"], a["normalized"] = np.round(data / 257).astype(np.uint8), 5121, True
        elif i in uvs and a["componentType"] == 5126 and data.min() >= 0 and data.max() <= 1:
            data, a["componentType"], a["normalized"] = np.round(data * 65535).astype(np.uint16), 5123, True
            a.pop("min", None), a.pop("max", None)
        block = data.tobytes()
        views.append({"buffer": 0, "byteOffset": len(out), "byteLength": len(block), **({"target": v["target"]} if "target" in v else {})})
        a["bufferView"], out = i, out + block + b"\0" * (-len(block) % 4)
        a.pop("byteOffset", None)
    doc["bufferViews"], doc["buffers"] = views, [{"byteLength": len(out)}]
    head = json.dumps(doc, separators=(",", ":")).encode()
    head += b" " * (-len(head) % 4)
    with open(path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(head) + len(out)) + struct.pack("<I4s", len(head), b"JSON") + head + struct.pack("<I4s", len(out), b"BIN\0") + out)


if __name__ == "__main__":
    for name in sys.argv[1:]:
        slim(name)
