#!/usr/bin/env python3
"""Rend à une tenue recolorée (tenue.py) la tête d'origine de son corps : la teinte débordait sur les cheveux,
la barbe et les lèvres. Usage : tenue_tete.py CORPS TENUE.jpg [TENUE.jpg …]"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "visage"))
from paupieres import tete  # noqa: E402

from glb_alleger import accessor_array, read_glb  # noqa: E402


def main(corps: str, tenues: list[str]) -> None:
    _pos, uv, tri, origine = tete(corps)
    gltf, blob = read_glb(f"assets/personnages/{corps}/{corps}.glb")
    node = max((n for n in gltf["nodes"] if "mesh" in n and "skin" in n), key=lambda n: gltf["accessors"][
        gltf["meshes"][n["mesh"]]["primitives"][0]["indices"]]["count"])
    names = [gltf["nodes"][k].get("name", "") for k in gltf["skins"][node["skin"]]["joints"]]
    a = gltf["meshes"][node["mesh"]]["primitives"][0]["attributes"]
    joints, w = (accessor_array(gltf, blob, a[k]) for k in ("JOINTS_0", "WEIGHTS_0"))
    held = (w * np.isin(joints, [i for i, n in enumerate(names) if "Head" in n])).sum(1) / np.maximum(w.sum(1), 1e-9)
    for path in tenues:
        tenue = Image.open(path).convert("RGB")
        size = tenue.size
        mask = Image.new("L", size)
        draw = ImageDraw.Draw(mask)
        for t in tri[(held[tri] > .5).all(axis=1)]:
            draw.polygon([(u % 1 * size[0], v % 1 * size[1]) for u, v in uv[t]], fill=255)
        mask = mask.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(1))
        tenue.paste(Image.fromarray(origine).resize(size, Image.LANCZOS), (0, 0), mask)
        tenue.save(path, quality=88)
        print(path, size, os.path.getsize(path) // 1024, "Ko")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
