#!/usr/bin/env python3
"""Écrit les musiques de région du Trône vacant (KH Music Pro 0.38) dans art/audio/khm/regions/.

Un projet par région, deux sections entre repères (« jour », « nuit »), réglé pour l'export V38
« chaque section entre repères » en Ogg, « boucle pour jeu vidéo » cochée : Kevin peut ouvrir
le projet, le retoucher et l'exporter tel quel depuis l'appli. Sans écran :
`node tools/audio/rendre_sections.cjs`, puis `tools/audio/importer.py --section`.
Relancer ce script écrase les .khm : ne plus le faire une fois qu'un morceau a été retouché.

Usage : tools/audio/composer_regions.py [dossier] [région…]
"""
from __future__ import annotations

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from khm import write  # noqa: E402
from regions_a import REGIONS_A  # noqa: E402
from regions_b import REGIONS_B  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
REGIONS = {**REGIONS_A, **REGIONS_B}


def main(argv: list[str]) -> int:
    out = argv[1] if len(argv) > 1 else os.path.join(ROOT, "art", "audio", "khm", "regions")
    only = set(argv[2:])
    os.makedirs(out, exist_ok=True)
    for name, build in REGIONS.items():
        if only and name not in only:
            continue
        write(os.path.join(out, f"{name}.khm"), build())
        print(f"{name}.khm")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
