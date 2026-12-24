"""Exporte les pièces des Lacs de brume : python jeu_brume.py [pièce…] (module bpy). Même chaîne que [jeu_savanes.py]."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: F401  (donne mathutils aux modules suivants)
import brume
import brume_lacs as lacs
import jeu_savanes
import maisons_vent
import pieces

BASE = pieces.palette


def palette():
    m = brume.colors(BASE())
    for name, soft in (("riz", .3), ("saule", .22), ("filet", .06), ("natte", .06), ("roseau_vert", .3)):
        m[name]["souple"] = soft
    m["ambre"]["lueur"] = .7
    return m


NONE = ("rien",)
PIECES = {
    "case_obus": (brume.hut, 1, NONE), "case_conseil": (brume.hut_twin, 2, NONE), "grenier_riz": (brume.granary, 3, NONE),
    "puits_brume": (brume.mist_well, 4, NONE), "puits_eteint": (brume.dead_well, 5, NONE), "grand_puits": (brume.great_well, 6, ("grand_coeur",)),
    "filet_brume": (lacs.fog_net, 7, NONE), "lampe_lacs": (lacs.lamp, 8, NONE), "ponton_roseaux": (lacs.reed_quay, 9, NONE, False), "porte_lacs": (lacs.gate, 10, NONE),
    "pirogue_roseaux": (lacs.reed_boat, 11, NONE, False), "abri_nattes": (lacs.shelter, 12, NONE), "palissade_lance": (lacs.palisade, 13, NONE), "cage_otages": (lacs.cage, 14, NONE),
    "torche_lance": (lacs.torch, 15, NONE), "saule": (lacs.willow, 16, NONE), "riz": (lacs.rice, 17, NONE), "riziere": (lacs.paddy, 21, NONE, False), "galet_lacs": (lacs.boulder, 18, NONE), "heron": (lacs.heron, 19, NONE),
    "jarres_lacs": (maisons_vent.jars, 20, NONE),
}

if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/lacs")
    jeu_savanes.PALETTE = palette
    for key in sys.argv[1:] or PIECES:
        jeu_savanes.export(key, *PIECES[key])
