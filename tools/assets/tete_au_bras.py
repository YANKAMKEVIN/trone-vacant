#!/usr/bin/env python3
"""Rattache à la tête les points du crâne ou de la coiffe qu'un rig automatique a accrochés à un bras (bonnet du
berger étiré en pointe dès qu'il bougeait). Usage : tete_au_bras.py CORPS.glb [--ecrire]"""
import sys

import numpy as np

from glb_alleger import accessor_array, read_glb

CT = {5121: np.uint8, 5123: np.uint16, 5126: np.float32}


def main(path: str, write: bool) -> int:
    gltf, blob = read_glb(path)
    raw = bytearray(open(path, "rb").read())
    base = raw.find(bytes(blob[:64]))
    fixed = 0
    for node in (n for n in gltf["nodes"] if "mesh" in n and "skin" in n):
        skin = gltf["skins"][node["skin"]]
        names = [gltf["nodes"][k].get("name", "") for k in skin["joints"]]
        bind = accessor_array(gltf, blob, skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
        head = next(i for i, n in enumerate(names) if n.endswith("Head"))
        at = np.linalg.inv(bind)[head][:3, 3]
        arms = [i for i, n in enumerate(names) if any(k in n for k in ("Arm", "Hand", "Shoulder"))]
        for prim in gltf["meshes"][node["mesh"]]["primitives"]:
            a = prim["attributes"]
            pos, joints, w = (accessor_array(gltf, blob, a[k]) for k in ("POSITION", "JOINTS_0", "WEIGHTS_0"))
            held = (w * np.isin(joints, arms)).sum(1) / np.maximum(w.sum(1), 1e-9)
            bad = np.where((pos[:, 1] > at[1] + .06) & (np.hypot(*(pos[:, [0, 2]] - at[[0, 2]]).T) < .3) & (held > .02))[0]
            fixed += len(bad)
            for key, value in (("JOINTS_0", head), ("WEIGHTS_0", None)):
                acc = gltf["accessors"][a[key]]
                view, kind = gltf["bufferViews"][acc["bufferView"]], np.dtype(CT[acc["componentType"]])
                one = 1.0 if kind == np.float32 else np.iinfo(kind).max
                row = np.array([value, 0, 0, 0] if value is not None else [one, 0, 0, 0], kind).tobytes()
                step = view.get("byteStride", len(row))
                start = base + view.get("byteOffset", 0) + acc.get("byteOffset", 0)
                for v in bad:
                    raw[start + v * step:start + v * step + len(row)] = row
    print(f"{path} : {fixed} points rattachés à la tête")
    if write and fixed:
        open(path, "wb").write(raw)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], "--ecrire" in sys.argv))
