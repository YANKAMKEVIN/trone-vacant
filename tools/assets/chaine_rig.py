#!/usr/bin/env python3
"""Squelette en chaîne et animations d'un corps sans pattes (serpent, poisson) ou d'un objet.

Pour ce que Mixamo et `quadrupede_rig.py` ne savent pas animer : une chaîne d'os `chaine_*` posée
le long du corps, de la queue (+z) à la tête (−z, l'avant dans Godot), poids de peau partagés entre les deux os les
plus proches le long de l'axe, et des animations procédurales en boucle (`chaine_anim.py`) :
- serpent / poisson : repos (ondulation lente), marche et course (onde qui court le long du
  corps), attaque (le corps se ramasse, la tête se dresse puis frappe) ;
- objet : un seul os à la base, repos (léger balancement : mannequin, poteau, treuil).
Sortie comme `quadrupede_rig.py` : échelle cuite (HAUTEUR mètres, base à y = 0, même avant que
les bêtes),
texture JPEG, 4 os par sommet ; dans `modeles.json` : `"squelette": "chaine"`, `yaw_offset_deg` 0.

Usage : tools/assets/chaine_rig.py ENTREE.glb SORTIE.glb HAUTEUR_M serpent|poisson|objet
        [TEXTURE_PX] [--tete=+z|-z|+x|-x] [--os=N]
"""
from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chaine_anim import clips  # noqa: E402
from quadrupede_rig import load, normalise, orient, write  # noqa: E402

STYLES = ("serpent", "poisson", "objet")


def chain(pos: np.ndarray, count: int) -> np.ndarray:
    """Points de la chaîne : `count` os répartis de la queue à la tête, à mi-hauteur du corps
    dans chaque tranche (un objet : un seul os, au sol, au centre)."""
    if count == 1:
        return np.zeros((1, 3))
    lo, hi = pos[:, 2].min(), pos[:, 2].max()
    zs = np.linspace(hi - 0.04 * (hi - lo), lo + 0.04 * (hi - lo), count)  # queue (+z) → tête (−z)
    half = (hi - lo) / (2 * (count - 1))
    pts = []
    for z in zs:
        sl = pos[np.abs(pos[:, 2] - z) <= half]
        sl = sl if len(sl) else pos
        pts.append([float(np.median(sl[:, 0])), float((sl[:, 1].min() + sl[:, 1].max()) / 2), z])
    return np.array(pts)


def skin(pos: np.ndarray, pts: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Deux os par sommet, en proportion de sa place le long de la chaîne."""
    n = len(pos)
    j4 = np.zeros((n, 4), np.uint16)
    w4 = np.zeros((n, 4), np.float32)
    if len(pts) == 1:
        w4[:, 0] = 1.0
        return j4, w4
    along = -pts[:, 2]  # croissant de la queue à la tête
    z = np.clip(-pos[:, 2], along[0], along[-1])
    seg = np.clip(np.searchsorted(along, z) - 1, 0, len(pts) - 2)
    t = (z - along[seg]) / np.maximum(along[seg + 1] - along[seg], 1e-6)
    j4[:, 0], j4[:, 1] = seg, seg + 1
    w4[:, 0], w4[:, 1] = 1.0 - t, t
    return j4, w4


def rig(src_path: str, height: float, style: str, tete: str | None, count: int):
    src = load(src_path)
    pos = orient(src["pos"], tete) if style != "objet" or tete else src["pos"]
    pos = normalise(pos, height)
    pts = chain(pos, 1 if style == "objet" else count)
    names = [f"chaine_{i}" for i in range(len(pts))]
    parents = [i - 1 for i in range(len(pts))]
    j4, w4 = skin(pos, pts)
    return src, pos, names, parents, pts, j4, w4


def main(argv: list[str]) -> int:
    opts = {o.split("=", 1)[0]: o.split("=", 1)[1] for o in argv if o.startswith("--") and "=" in o}
    args = [a for a in argv if not a.startswith("--")]
    if len(args) < 4 or args[3] not in STYLES:
        print(__doc__)
        return 2
    style = args[3]
    tex_px = int(args[4]) if len(args) > 4 else 1024
    count = int(opts.get("--os", "10" if style == "serpent" else "6"))
    src, pos, names, parents, pts, j4, w4 = rig(args[0], float(args[2]), style, opts.get("--tete"), count)
    anims = clips(style, len(names), float(pos[:, 2].max() - pos[:, 2].min()), pts[0])
    write(args[1], src, pos, j4, w4, names, parents, pts, anims, tex_px)
    print(f"{args[1]} : {len(src['tri'])} triangles, {len(names)} os, clips {', '.join(anims)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
