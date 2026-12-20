#!/usr/bin/env python3
"""Écrit les musiques des chapitres 12 à 14 (KH Music Pro) dans art/audio/khm/chapitres/.

Un projet par morceau (`chapitres.py`) : Kevin peut l'ouvrir, le retoucher et l'exporter.
Rendu sans écran et import : `tools/audio/rendre_chapitres.sh`.
Relancer ce script écrase les .khm : ne plus le faire une fois qu'un morceau a été retouché.

Usage : tools/audio/composer_chapitres.py [dossier] [morceau…]
"""
from __future__ import annotations

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from chapitres import MORCEAUX  # noqa: E402
from khm import write  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def main(argv: list[str]) -> int:
    out = argv[1] if len(argv) > 1 else os.path.join(ROOT, "art", "audio", "khm", "chapitres")
    only = set(argv[2:])
    os.makedirs(out, exist_ok=True)
    for name, build in MORCEAUX.items():
        if only and name not in only:
            continue
        write(os.path.join(out, f"{name}.khm"), build())
        print(f"{name}.khm")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
