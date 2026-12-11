"""Tests de glb_vers_obj.py (lot A10) : un maillage en triangles séparés (sortie de TRELLIS)
arrive soudé dans l'OBJ envoyé à Mixamo, sinon l'auto-rigger échoue sans message.

Lancer : python3 -m unittest discover tools/assets -p "test_*.py"
"""
from __future__ import annotations

import io
import json
import os
import struct
import sys
import tempfile
import unittest
import zipfile

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import glb_vers_obj  # noqa: E402


def soup_glb(path: str) -> None:
    """Deux triangles qui partagent une arête, chacun avec ses propres sommets (6 au lieu de 4)."""
    pos = np.array([[0, 0, 0], [1, 0, 0], [0, 2, 0], [1, 0, 0], [1, 2, 0], [0, 2, 0]], np.float32)
    uv = np.array([[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]], np.float32)
    idx = np.arange(6, dtype=np.uint16)
    png = io.BytesIO()
    Image.new("RGB", (4, 4), (120, 80, 60)).save(png, "PNG")
    chunks = [pos.tobytes(), uv.tobytes(), idx.tobytes() + b"\0\0", png.getvalue()]
    views, offset = [], 0
    for chunk in chunks:
        views.append({"buffer": 0, "byteOffset": offset, "byteLength": len(chunk)})
        offset += len(chunk)
    binary = b"".join(chunks)
    binary += b"\0" * (-len(binary) % 4)
    gltf = {
        "asset": {"version": "2.0"},
        "buffers": [{"byteLength": len(binary)}],
        "bufferViews": views,
        "accessors": [
            {"bufferView": 0, "componentType": 5126, "count": 6, "type": "VEC3"},
            {"bufferView": 1, "componentType": 5126, "count": 6, "type": "VEC2"},
            {"bufferView": 2, "componentType": 5123, "count": 6, "type": "SCALAR"},
        ],
        "images": [{"bufferView": 3, "mimeType": "image/png"}],
        "meshes": [{"primitives": [{"attributes": {"POSITION": 0, "TEXCOORD_0": 1}, "indices": 2}]}],
    }
    text = json.dumps(gltf).encode()
    text += b" " * (-len(text) % 4)
    total = 12 + 8 + len(text) + 8 + len(binary)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total))
        f.write(struct.pack("<II", len(text), 0x4E4F534A) + text)
        f.write(struct.pack("<II", len(binary), 0x004E4942) + binary)


class GlbVersObjTest(unittest.TestCase):
    def test_triangle_soup_is_welded(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            src, out = os.path.join(tmp, "soupe.glb"), os.path.join(tmp, "sortie.zip")
            soup_glb(src)
            glb_vers_obj.convert(src, out, 1.8)
            obj = zipfile.ZipFile(out).read("modele.obj").decode().splitlines()
        vertices = [line for line in obj if line.startswith("v ")]
        faces = [line.split()[1:] for line in obj if line.startswith("f ")]
        self.assertEqual(len(vertices), 4, "les sommets confondus sont soudés")
        self.assertEqual(len(faces), 2)
        shared = {c.split("/")[0] for c in faces[0]} & {c.split("/")[0] for c in faces[1]}
        self.assertEqual(len(shared), 2, "les deux triangles partagent leur arête")
        heights = [float(line.split()[2]) for line in vertices]
        self.assertAlmostEqual(min(heights), 0.0)
        self.assertAlmostEqual(max(heights), 1.8, places=4)
        texcoords = [line for line in obj if line.startswith("vt ")]
        self.assertEqual(len(texcoords), 6, "les UV gardent un indice par coin")


if __name__ == "__main__":
    unittest.main()
