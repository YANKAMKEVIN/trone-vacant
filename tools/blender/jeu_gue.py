"""Exporte les pièces du gué et du camp de l'Aube : python jeu_gue.py [pièce…] (module bpy). Même chaîne que [jeu_savanes.py]."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: F401  (donne mathutils aux modules suivants)
import gue
import jeu_savanes
import pieces

BASE = pieces.palette


def palette():
    m = gue.colors(BASE())
    for name in ("toile", "toile_or"):
        m[name]["souple"] = .1
    for name in ("ambre", "aube"):
        m[name]["lueur"] = .7
    return m


NONE = ("rien",)
PIECES = {
    "demi_anneau": (gue.half_ring, 1, NONE), "arc_aube": (gue.dawn_arc, 2, NONE, False), "relais_aube": (gue.relay, 3, NONE), "toile_aube": (gue.dawn_tent, 4, NONE), "tente_conseil": (gue.council, 5, NONE), "table_aube": (gue.map_table, 6, NONE),
    "arbre_fendu": (gue.struck_tree, 7, NONE), "borne_gue": (gue.ford_post, 8, NONE), "charrette": (gue.cart, 9, NONE), "dalles_gue": (gue.ford_slabs, 10, NONE, False),
}

if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/gue")
    jeu_savanes.PALETTE = palette
    for key in sys.argv[1:] or PIECES:
        jeu_savanes.export(key, *PIECES[key])
