"""Exporte les pièces des Monts Voilés : python jeu_monts.py [pièce…] (module bpy). Même chaîne que [jeu_savanes.py]."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: F401  (donne mathutils aux modules suivants)
import jeu_savanes
import maisons_vent
import monts
import monts_cimes as cimes
import pieces

BASE = pieces.palette


def palette():
    m = monts.colors(BASE())
    for name, soft in (("aiguille", .06), ("aiguille_claire", .06), ("indigo", .3), ("blanc", .3)):
        m[name]["souple"] = soft
    m["ambre"]["lueur"] = .7
    return m


NONE = ("rien",)
PIECES = {
    "maison_monts": (monts.house, 1, NONE), "maison_etage": (monts.tall_house, 2, NONE), "grande_maison": (monts.great_house, 3, NONE), "abri_monts": (monts.shelter, 4, NONE), "porte_monts": (monts.gate, 5, NONE),
    "muret_monts": (monts.low_wall, 6, NONE), "stele_monts": (monts.stele, 7, NONE), "grande_stele": (monts.great_stele, 8, NONE), "cercle_rois": (cimes.kings_circle, 9, NONE, False), "anneau_souffle": (cimes.breath_ring, 10, NONE),
    "arene_sable": (cimes.arena, 11, NONE, False), "dallage_monts": (cimes.paving, 24, NONE, False), "poteau_exercice": (cimes.post, 12, NONE), "forge_sommet": (cimes.summit_forge, 13, ("forge_flamme",)), "tas_charbon": (cimes.coal, 14, NONE), "mat_rubans": (cimes.flag, 15, NONE), # torchere : tools/assets/torchere.py
    "pin_tordu": (cimes.twisted_pine, 17, NONE), "pin_tordu_b": (lambda m, rng: cimes.twisted_pine(m, rng, -.8), 18, NONE), "pin_droit": (cimes.pine, 19, NONE), "rocher_monts": (cimes.boulder, 20, NONE), "nid_aigle": (cimes.nest, 21, NONE), "mat_chasseurs": (cimes.hunter_pole, 22, NONE),
    "jarres_monts": (maisons_vent.jars, 23, NONE),
}

if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/monts")
    jeu_savanes.PALETTE = palette
    for key in sys.argv[1:] or PIECES:
        jeu_savanes.export(key, *PIECES[key])
