"""Exporte les pièces de la Source : python jeu_source.py [pièce…] (module bpy). Même chaîne que [jeu_savanes.py]."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: F401  (donne mathutils aux modules suivants)
import jeu_savanes
import maisons_vent
import pieces
import source
import source_kossa as kossa

BASE = pieces.palette


def palette():
    m = source.colors(BASE())
    for name, soft in (("feuille", .14), ("fleur", .14), ("fleur_rose", .14)):
        m[name]["souple"] = soft
    m["ambre"]["lueur"] = .7
    return m


NONE = ("rien",)
PIECES = {
    "case_source": (source.hut, 1, NONE), "case_source_haute": (lambda m, rng: source.hut(m, rng, 2.9, 3.4, 4.2), 2, NONE), "maison_soins": (source.hall, 3, NONE), "bassin_sacre": (source.sacred_basin, 4, ("rien",)),
    "pilier_glyphes": (source.glyph_pillar, 5, NONE), "pierre_glyphes": (source.glyph_stone, 6, NONE), "autel_pelerins": (source.altar, 7, NONE), "ruche": (source.beehive, 8, NONE), "frangipanier": (source.frangipani, 9, NONE),
    "canal": (kossa.channel, 10, NONE, False), "muret_moussu": (kossa.mossy_wall, 11, NONE), "jardin": (kossa.garden, 12, NONE), "lampe_source": (kossa.lamp, 13, NONE), "pont_emporte": (kossa.broken_bridge, 14, NONE, False), "grotte": (kossa.cave, 15, NONE),
    "case_kossa": (kossa.stilt_hut, 16, NONE), "arbre_kossa": (kossa.council_tree, 17, NONE), "claie_digue": (kossa.wicker, 18, NONE), "arbre_marais": (kossa.marsh_tree, 19, NONE), "passerelle_kossa": (kossa.causeway, 20, NONE, False), "buisson_fleuri": (kossa.swarm, 21, NONE),
    "eboulis": (kossa.landslide, 23, NONE), "jarres_source": (maisons_vent.jars, 22, NONE),
}

if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/source")
    jeu_savanes.PALETTE = palette
    for key in sys.argv[1:] or PIECES:
        jeu_savanes.export(key, *PIECES[key])
