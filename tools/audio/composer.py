#!/usr/bin/env python3
"""Écrit les projets KH Music Pro du Trône vacant dans art/audio/khm/.

Ces .khm sont des premiers jets : Kevin les ouvre dans KH Music Pro, les écoute, les retouche,
puis exporte en WAV (bouton Exporter) ; `tools/audio/importer.py` en fait les OGG du jeu.
Relancer ce script écrase les .khm : ne plus le faire une fois qu'un morceau a été retouché.

Usage : tools/audio/composer.py [dossier]
"""
from __future__ import annotations

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bruitages  # noqa: E402
import jingles  # noqa: E402
import morceau_combat  # noqa: E402
import morceau_salle  # noqa: E402
from khm import write  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PIECES = {
    "salle_du_trone": morceau_salle.build,
    "combat": morceau_combat.build,
    "victoire": jingles.victoire,
    "defaite": jingles.defaite,
    "bruitages_interface": bruitages.interface,
    "bruitages_combat": bruitages.combat,
}


def main(argv: list[str]) -> int:
    out = argv[1] if len(argv) > 1 else os.path.join(ROOT, "art", "audio", "khm")
    os.makedirs(out, exist_ok=True)
    for name, build in PIECES.items():
        write(os.path.join(out, f"{name}.khm"), build())
        print(f"{name}.khm")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
