#!/usr/bin/env python3
"""Couleur des paupières des visages `projete` (data/personnages/mimiques.json) : la peau peinte juste au-dessus
de chaque œil. La peinture de ces visages est en morceaux : l'étirer pour fermer l'œil allait chercher la
couleur d'un vêtement. Usage : python3 tools/assets/visage/paupieres.py (réécrit `paupiere`)."""
import io
import json
import os
import re
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from glb_alleger import accessor_array, read_glb  # noqa: E402

DONNEES = "data/personnages/mimiques.json"


def tete(corps: str):
    """Sommets du corps autour de l'os de la tête, coordonnées de peinture, triangles, image."""
    gltf, blob = read_glb(f"assets/personnages/{corps}/{corps}.glb")
    nodes = [n for n in gltf["nodes"] if "mesh" in n and "skin" in n]
    node = max(nodes, key=lambda n: gltf["accessors"][gltf["meshes"][n["mesh"]]["primitives"][0]["indices"]]["count"])
    skin, prim = gltf["skins"][node["skin"]], gltf["meshes"][node["mesh"]]["primitives"][0]
    names = [gltf["nodes"][k].get("name", "") for k in skin["joints"]]
    bind = accessor_array(gltf, blob, skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
    head = next(i for i, n in enumerate(names) if n.endswith("Head"))
    pos = accessor_array(gltf, blob, prim["attributes"]["POSITION"])
    pos = (bind[head] @ np.c_[pos, np.ones(len(pos))].T).T[:, :3]
    uv = accessor_array(gltf, blob, prim["attributes"]["TEXCOORD_0"]).astype(float)
    tri = accessor_array(gltf, blob, prim["indices"]).reshape(-1, 3).astype(int)
    tex = gltf["materials"][prim["material"]]["pbrMetallicRoughness"]["baseColorTexture"]["index"]
    view = gltf["bufferViews"][gltf["images"][gltf["textures"][tex]["source"]]["bufferView"]]
    start = view.get("byteOffset", 0)
    return pos, uv, tri, np.array(Image.open(io.BytesIO(bytes(blob[start:start + view["byteLength"]]))).convert("RGB"))


def couleur(pos, uv, tri, image, x: float, y: float):
    """Texel vu de face en (x, y) : le triangle le plus en avant ; None hors du visage."""
    a, b, c = (pos[tri[:, k]] for k in range(3))
    d = (b[:, 1] - c[:, 1]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 1] - c[:, 1])
    d = np.where(abs(d) < 1e-12, 1e-12, d)
    u = ((b[:, 1] - c[:, 1]) * (x - c[:, 0]) + (c[:, 0] - b[:, 0]) * (y - c[:, 1])) / d
    v = ((c[:, 1] - a[:, 1]) * (x - c[:, 0]) + (a[:, 0] - c[:, 0]) * (y - c[:, 1])) / d
    w = 1 - u - v
    hit = np.where((u >= 0) & (v >= 0) & (w >= 0))[0]
    if len(hit) == 0:
        return None
    k = hit[np.argmax((u * a[:, 2] + v * b[:, 2] + w * c[:, 2])[hit])]
    s, t = u[k] * uv[tri[k, 0]] + v[k] * uv[tri[k, 1]] + w[k] * uv[tri[k, 2]]
    h, l = image.shape[:2]
    return image[int(t % 1 * h) % h, int(s % 1 * l) % l]


def main() -> None:
    text = open(DONNEES, encoding="utf-8").read()
    for corps, marks in json.loads(text)["visages"].items():
        if not marks.get("projete") or "oeil_g" not in marks:
            continue
        body = tete(corps)
        seen = []
        for eye, brow in ((marks["oeil_g"], marks["sourcils"][0]), (marks["oeil_d"], marks["sourcils"][1])):
            top = eye[2] - eye[3]
            for along in np.linspace(.25, .75, 9):
                for up in (.3, .45, .6):
                    texel = couleur(*body, eye[0] + (eye[1] - eye[0]) * along, -(top + (brow - top) * up))
                    if texel is not None:
                        seen.append(texel)
        tone = "%02x%02x%02x" % tuple(int(v) for v in np.median(np.array(seen), axis=0))
        line = re.search(r'    "%s": \{.*' % corps, text).group(0)
        new = re.sub(r', "paupiere": "\w+"', "", line)
        new = re.sub(r'\}(,?)$', r', "paupiere": "%s"}\1' % tone, new)
        text = text.replace(line, new)
        print(corps, tone)
    open(DONNEES, "w", encoding="utf-8").write(text)


if __name__ == "__main__":
    main()
