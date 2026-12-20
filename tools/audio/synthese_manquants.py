#!/usr/bin/env python3
"""Les sons qui manquaient aux lieux 2D (liste `a_generer.json`), faits par synthèse numérique,
sans crédit payant ni source extérieure : pas sur eau, pierre, métal, boue et sable (4 variantes
chacun), pont-levis, bannière plantée, choc de bouclier, flèche qui passe, sceau, et cinq ambiances
en boucle sans couture (foule de bataille, cachot, nuit du palais, bourdonnement ancien, treuil).

Reproductible (graines fixes). Usage : python3 tools/audio/synthese_manquants.py [racine du dépôt]
Prérequis : numpy et ffmpeg (libvorbis). Ensuite : python3 tools/audio/mesure_niveaux.py --corriger.
"""
from __future__ import annotations

import hashlib
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth_ambiances import AMBIANCES  # noqa: E402
from synth_base import RATE, ROOT, normalize, write_ogg  # noqa: E402
from synth_objets import SONS  # noqa: E402
from synth_pas import SOLS, pas  # noqa: E402

LOOP_LUFS = -24.0  # [D] le volume de chaque couche se règle ensuite dans les données (mesure_niveaux --corriger)
DESTINATIONS = {"pont_levis": "sons/objets", "banniere_plantee": "sons/objets", "coup_bouclier": "sons/combat",
                "fleche_passe": "sons/combat", "sort_glace_ou_sceau": "sons/combat"}


CHARS = "abcdefghijklmnopqrstuvwxy0123456789"[:34]
IMPORT = """[remap]

importer="oggvorbisstr"
type="AudioStreamOggVorbis"
uid="uid://{uid}"
path="res://.godot/imported/{nom}-{md5}.oggvorbisstr"

[deps]

source_file="{res}"
dest_files=["res://.godot/imported/{nom}-{md5}.oggvorbisstr"]

[params]

loop=false
loop_offset=0
bpm=0
beat_count=0
bar_beats=4
"""


def ecrire_import(chemin: str, racine: str) -> None:
    """Fiche d'import Godot du fichier (comme celle que l'éditeur écrit : sans elle, la CI l'ajouterait).
    Le uid vient de l'empreinte du chemin : même fiche à chaque exécution."""
    res = "res://" + os.path.relpath(chemin, racine).replace(os.sep, "/")
    md5 = hashlib.md5(res.encode()).hexdigest()
    k = int(md5[:16], 16)
    uid = ""
    for _ in range(12):
        uid += CHARS[k % len(CHARS)]
        k //= len(CHARS)
    with open(chemin + ".import", "w", encoding="utf-8") as f:
        f.write(IMPORT.format(uid=uid, nom=os.path.basename(chemin), md5=md5, res=res))


def rendre(racine: str) -> list[str]:
    base = os.path.join(racine, "assets", "audio")
    ecrits = []
    for sol in SOLS:
        for n in range(1, 5):
            chemin = os.path.join(base, "sons", "monde", f"pas_{sol}_{n}.ogg")
            write_ogg(pas(sol, n)[:, None], chemin, quality=4)
            ecrits.append(chemin)
    for nom, fabrique in SONS.items():
        chemin = os.path.join(base, DESTINATIONS[nom], nom + ".ogg")
        write_ogg(fabrique()[:, None], chemin, quality=4)
        ecrits.append(chemin)
    for nom, (fabrique, _duree) in AMBIANCES.items():
        y, _lufs, _crete = normalize(fabrique()[:, None], LOOP_LUFS)
        chemin = os.path.join(base, "ambiance", nom + ".ogg")
        write_ogg(y, chemin, quality=3)
        ecrits.append(chemin)
    for chemin in ecrits:
        ecrire_import(chemin, racine)
    return ecrits


if __name__ == "__main__":
    for chemin in rendre(sys.argv[1] if len(sys.argv) > 1 else ROOT):
        print(os.path.relpath(chemin, ROOT), os.path.getsize(chemin) // 1024, "Ko")
