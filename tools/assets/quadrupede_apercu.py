#!/usr/bin/env python3
"""Aperçu d'une bête riguée par quadrupede_rig.py, sans Godot : pose le maillage (peau linéaire)
à quelques instants de chaque animation et dessine des vues de profil, os en rouge.

Usage : tools/assets/quadrupede_apercu.py BETE.glb SORTIE.png [clip,clip…]
"""
from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from glb_alleger import accessor_array, read_glb  # noqa: E402


def qmat(q: np.ndarray) -> np.ndarray:
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def sample(gltf, blob, anim, t: float) -> dict:
    out = {}
    for ch in anim["channels"]:
        s = anim["samplers"][ch["sampler"]]
        times = accessor_array(gltf, blob, s["input"])
        vals = accessor_array(gltf, blob, s["output"])
        i = int(np.clip(np.searchsorted(times, t) - 1, 0, len(times) - 2))
        f = np.clip((t - times[i]) / max(times[i + 1] - times[i], 1e-9), 0, 1)
        v = vals[i] * (1 - f) + vals[i + 1] * f
        out[(ch["target"]["node"], ch["target"]["path"])] = v / np.linalg.norm(v) if len(v) == 4 else v
    return out


def pose(gltf, blob, anim, t: float):
    skin = gltf["skins"][0]
    joints = skin["joints"]
    ibm = accessor_array(gltf, blob, skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
    parent = {c: i for i, n in enumerate(gltf["nodes"]) for c in n.get("children", [])}
    vals = sample(gltf, blob, anim, t) if anim else {}
    world = {}

    def get(n: int) -> np.ndarray:
        if n in world:
            return world[n]
        node = gltf["nodes"][n]
        m = np.eye(4)
        m[:3, :3] = qmat(vals.get((n, "rotation"), node.get("rotation", [0, 0, 0, 1])))
        m[:3, 3] = vals.get((n, "translation"), node.get("translation", [0, 0, 0]))
        p = parent.get(n)
        world[n] = (get(p) @ m) if p is not None and p in joints else m
        return world[n]

    mats = np.array([get(j) @ ibm[k] for k, j in enumerate(joints)])
    prim = gltf["meshes"][0]["primitives"][0]["attributes"]
    pos = accessor_array(gltf, blob, prim["POSITION"]).astype(np.float64)
    jw = accessor_array(gltf, blob, prim["JOINTS_0"]).astype(int)
    ww = accessor_array(gltf, blob, prim["WEIGHTS_0"])
    hom = np.c_[pos, np.ones(len(pos))]
    out = np.zeros((len(pos), 3))
    for k in range(4):
        out += ww[:, k:k + 1] * np.einsum("nij,nj->ni", mats[jw[:, k]], hom)[:, :3]
    bones = np.array([get(j)[:3, 3] for j in joints])
    return out, bones


def main(argv: list[str]) -> int:
    from PIL import Image, ImageDraw
    gltf, blob = read_glb(argv[0])
    anims = {a["name"]: a for a in gltf.get("animations", [])}
    wanted = argv[2].split(",") if len(argv) > 2 else list(anims)
    cols, cell = 4, 300
    rows = [("repos du squelette", None)] + [(n, anims[n]) for n in wanted]
    pts0, _ = pose(gltf, blob, None, 0)
    scale = 0.8 * cell / max(np.ptp(pts0[:, 2]), np.ptp(pts0[:, 1]))
    img = Image.new("RGB", (cols * cell, len(rows) * cell), (235, 235, 235))
    draw = ImageDraw.Draw(img)
    for r, (name, anim) in enumerate(rows):
        dur = 0.0
        if anim:
            dur = max(float(accessor_array(gltf, blob, s["input"]).max()) for s in anim["samplers"])
        for c in range(cols):
            t = dur * c / cols
            pts, bones = pose(gltf, blob, anim, t)
            axis = 2 if c < cols - 1 else 0  # dernière colonne : vue de face
            ox, oy = c * cell + cell / 2, (r + 1) * cell - 20
            for p in pts[::2]:
                x, y = ox + p[axis] * scale, oy - p[1] * scale
                draw.point((x, y), fill=(70, 80, 100))
            for b in bones:
                x, y = ox + b[axis] * scale, oy - b[1] * scale
                draw.ellipse((x - 2, y - 2, x + 2, y + 2), fill=(220, 30, 30))
            draw.line((c * cell, oy, (c + 1) * cell, oy), fill=(160, 160, 160))
            draw.text((c * cell + 4, r * cell + 4), f"{name} t={t:.2f}" + (" face" if axis == 0 else ""),
                      fill=(0, 0, 0))
    img.save(argv[1])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
