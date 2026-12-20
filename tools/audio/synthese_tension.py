#!/usr/bin/env python3
"""Rend la couche de tension de la discrétion 2D (`synth_tension.py`) en
`assets/audio/sons/monde/tension_discretion.ogg` (boucle sans couture, normalisée à −24 LUFS ; son
volume joué se règle ensuite par `python3 tools/audio/mesure_niveaux.py --corriger`).

Usage : python3 tools/audio/synthese_tension.py [racine du dépôt]   (numpy et ffmpeg)"""
from __future__ import annotations

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth_base import ROOT, normalize, write_ogg  # noqa: E402
from synth_tension import tension_discretion  # noqa: E402
from synthese_manquants import ecrire_import  # noqa: E402

LUFS = -24.0  # [D]


def rendre(racine: str) -> str:
    chemin = os.path.join(racine, "assets", "audio", "sons", "monde", "tension_discretion.ogg")
    y, _lufs, _crete = normalize(tension_discretion()[:, None], LUFS)
    write_ogg(y, chemin, quality=3)
    ecrire_import(chemin, racine)
    return chemin


if __name__ == "__main__":
    print(os.path.relpath(rendre(sys.argv[1] if len(sys.argv) > 1 else ROOT), ROOT))
