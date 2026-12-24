"""Exporte les pièces des Hautes Terres : python jeu_ardoise.py [pièce…] (module bpy). Même chaîne que [jeu_savanes.py]."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: F401  (donne mathutils aux modules suivants)
import ardoise
import ardoise_monts as monts
import jeu_savanes
import maisons_vent
import pieces

BASE = pieces.palette


def palette():
    m = ardoise.colors(BASE())
    for name, soft in (("senecon", .15), ("lobelie", .12), ("laine_rouge", .3), ("laine_bleue", .3), ("laine_ocre", .3)):
        m[name]["souple"] = soft
    m["ambre"]["lueur"] = .7
    return m


PIECES = {
    "case_pierre": (ardoise.hut, 1, ("rien",)),
    "maison_clan": (ardoise.tower_house, 2, ("rien",)),
    "tour_conique": (ardoise.cone_tower, 3, ("rien",)),
    "grande_enceinte": (ardoise.great_wall, 4, ("rien",)),
    "porte_enceinte": (ardoise.gate, 5, ("flotte_",)),
    "muret_enclos": (ardoise.fold, 6, ("rien",)),
    "bergerie": (ardoise.barn, 7, ("rien",)),
    "metier_laine": (ardoise.loom, 8, ("rien",)),
    "mat_laine": (ardoise.wool_mast, 23, ("rien",)),
    "pierre_serment": (monts.oath_stone, 9, ("flotte_",)),
    "feu_signal": (monts.beacon, 10, ("feu_flamme",)),
    "porte_fort": (monts.fort_gate, 11, ("rien",)),
    "pont_cordes": (monts.rope_bridge, 12, ("rien",), False),
    "lampe_pierre": (monts.lamp, 13, ("rien",)),
    "cairn": (monts.cairn, 14, ("rien",)),
    "pierre_levee": (monts.standing, 15, ("rien",)),
    "chaos_ardoise": (monts.slate, 16, ("rien",)),
    "senecon": (monts.groundsel, 17, ("rien",)),
    "lobelie": (monts.lobelia, 18, ("rien",)),
    "bruyere": (monts.heather, 19, ("rien",)),
    "plaque_neige": (monts.snow, 20, ("rien",)),
    "mouton": (monts.sheep, 21, ("rien",)),
    "jarres_terres": (maisons_vent.jars, 22, ("rien",)),
}

if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/hautes_terres")
    jeu_savanes.PALETTE = palette
    for key in sys.argv[1:] or PIECES:
        jeu_savanes.export(key, *PIECES[key])
