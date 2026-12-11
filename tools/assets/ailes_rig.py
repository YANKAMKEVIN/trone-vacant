#!/usr/bin/env python3
"""Squelette ailé et animations d'un oiseau ou d'une chauve-souris (modèle ailes déployées).

Pour ce que Mixamo, `quadrupede_rig.py` et `chaine_rig.py` ne savent pas animer : le modèle
arrive ailes ouvertes à l'horizontale (vol plané). Le script met l'envergure sur x et la tête
vers −z (l'avant dans Godot), cuit l'échelle (ENVERGURE mètres d'un bout d'aile à l'autre) et
lève le corps au-dessus du sol (centre à 0,6 m + 0,12 envergure [D] : l'oiseau vole sur place
au-dessus de sa case), puis pose neuf os `aile_*` (racine, tête, queue, trois par aile) et des
poids de peau : le corps entre tête, racine et queue le long de z, chaque aile par tranches de
|x| à partir de l'épaule (12 % de l'envergure [D]), avec un fondu sur l'épaule. Animations :
`ailes_anim.py`. Dans `modeles.json` : `"squelette": "ailes"`, `yaw_offset_deg` 0, et `taille`
= l'envergure.

Usage : tools/assets/ailes_rig.py ENTREE.glb SORTIE.glb ENVERGURE_M [TEXTURE_PX]
        [--tete=+z|-z] [--ailes=x|z]
  --ailes : axe des ailes dans le modèle d'entrée (défaut : le plus long à l'horizontale) ;
  --tete : où regarde la tête une fois les ailes sur x (défaut −z) ; relire l'aperçu.
"""
from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ailes_anim import clips  # noqa: E402
from quadrupede_rig import load, write  # noqa: E402

SHOULDER = 0.12  # demi-largeur du corps, en envergures [D]
WING_STOPS = (0.0, 0.45, 0.8)  # place des trois os sur l'aile, de l'épaule au bout


def place(pos: np.ndarray, span: float, ailes: str | None, tete: str | None) -> np.ndarray:
    """Ailes sur x, tête vers −z, envergure `span`, centre du corps levé au-dessus du sol."""
    ext = pos.max(axis=0) - pos.min(axis=0)
    axis = ailes or ("x" if ext[0] >= ext[2] else "z")
    if axis == "z":  # quart de tour autour de y : z → x
        pos = pos @ np.array([[0, 0, 1], [0, 1, 0], [-1, 0, 0]], float).T
    if tete == "+z":  # demi-tour autour de y
        pos = pos * [-1, 1, -1]
    centre = (pos.max(axis=0) + pos.min(axis=0)) / 2
    pos = (pos - centre) * (span / np.ptp(pos[:, 0]))
    return pos + [0, 0.6 + 0.12 * span, 0]


def skeleton(pos: np.ndarray, span: float) -> tuple[list[str], list[int], np.ndarray]:
    half = span / 2
    body = pos[np.abs(pos[:, 0]) <= SHOULDER * span]
    body = body if len(body) else pos
    y = float(np.median(body[:, 1]))
    front, back = float(body[:, 2].min()), float(body[:, 2].max())
    zc = float(np.median(body[:, 2]))
    names = ["aile_racine", "aile_tete", "aile_queue"]
    parents = [-1, 0, 0]
    pts = [[0.0, y, zc], [0.0, y, zc + 0.6 * (front - zc)], [0.0, y, zc + 0.5 * (back - zc)]]
    for side, sign in (("g", -1.0), ("d", 1.0)):
        for i, stop in enumerate(WING_STOPS):
            x = sign * (SHOULDER * span + stop * (half - SHOULDER * span))
            names.append(f"aile_{side}_{i}")
            parents.append(0 if i == 0 else len(names) - 2)
            pts.append([x, y, zc])
    return names, parents, np.array(pts)


def _body_weights(z: np.ndarray, pts: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Tête (1), racine (0), queue (2) le long de z : deux os par sommet."""
    zt, zr, zq = pts[1, 2], pts[0, 2], pts[2, 2]
    j = np.zeros((len(z), 2), np.uint16)
    w = np.zeros((len(z), 2), np.float32)
    ahead = z < zr
    t = np.clip((zr - z) / max(zr - zt, 1e-6), 0, 1)
    j[ahead] = [0, 1]
    w[ahead, 0], w[ahead, 1] = 1 - t[ahead], t[ahead]
    t = np.clip((z - zr) / max(zq - zr, 1e-6), 0, 1)
    j[~ahead] = [0, 2]
    w[~ahead, 0], w[~ahead, 1] = 1 - t[~ahead], t[~ahead]
    return j, w


def skin(pos: np.ndarray, pts: np.ndarray, span: float) -> tuple[np.ndarray, np.ndarray]:
    n = len(pos)
    j4 = np.zeros((n, 4), np.uint16)
    w4 = np.zeros((n, 4), np.float32)
    jb, wb = _body_weights(pos[:, 2], pts)
    shoulder = SHOULDER * span
    s = (np.abs(pos[:, 0]) - shoulder) / (span / 2 - shoulder)  # 0 à l'épaule, 1 au bout
    first = np.where(pos[:, 0] < 0, 3, 6)  # aile_g_0 ou aile_d_0
    seg = np.clip(np.searchsorted(WING_STOPS, s) - 1, 0, 1)
    lo, hi = np.take(WING_STOPS, seg), np.take(WING_STOPS, seg + 1)
    t = np.clip((s - lo) / (hi - lo), 0, 1)
    t = np.where(s > WING_STOPS[-1], 1.0, t)
    wing = np.clip(s / 0.15 + 0.5, 0, 1)  # fondu corps → aile autour de l'épaule
    j4[:, 0], j4[:, 1] = jb[:, 0], jb[:, 1]
    j4[:, 2], j4[:, 3] = first + seg, first + seg + 1
    w4[:, 0], w4[:, 1] = (1 - wing) * wb[:, 0], (1 - wing) * wb[:, 1]
    w4[:, 2], w4[:, 3] = wing * (1 - t), wing * t
    return j4, w4


def main(argv: list[str]) -> int:
    opts = {o.split("=", 1)[0]: o.split("=", 1)[1] for o in argv if o.startswith("--") and "=" in o}
    args = [a for a in argv if not a.startswith("--")]
    if len(args) < 3:
        print(__doc__)
        return 2
    span = float(args[2])
    tex_px = int(args[3]) if len(args) > 3 else 1024
    src = load(args[0])
    pos = place(src["pos"], span, opts.get("--ailes"), opts.get("--tete"))
    names, parents, pts = skeleton(pos, span)
    j4, w4 = skin(pos, pts, span)
    anims = clips(pts[0], span)
    write(args[1], src, pos, j4, w4, names, parents, pts, anims, tex_px)
    print(f"{args[1]} : {len(src['tri'])} triangles, {len(names)} os, clips {', '.join(anims)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
