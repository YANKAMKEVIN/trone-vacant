"""Exporte les pièces des Collines de fer : python jeu_fer.py [pièce…] (module bpy). Même chaîne que [jeu_savanes.py] : trois finesses,
couleur et occlusion dans les sommets, nœuds `tourne_*` et `flotte` animés dans le jeu ([WindMotion])."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: F401  (donne mathutils aux modules suivants)
import fer
import fer_collines as collines
import jeu_savanes
import lieux_vent
import maisons_vent
import pieces

BASE = pieces.palette


def palette():
    m = fer.colors(BASE())
    for name in ("euphorbe", "aloes"):
        m[name]["souple"] = .12
    return m


def gate(m, rng):
    """La porte du vent passée à la forge ; ici, on ne pend plus de fanions."""
    lieux_vent.gate(m, rng)
    for ob in [o for o in bpy.context.scene.objects if o.name.startswith("porte_fanions")]:
        bpy.data.objects.remove(ob)


PIECES = {
    "case_fer": (fer.house, 5, ("rien",)),
    "case_fer_haute": (lambda m, rng: fer.house(m, rng, 3.5, 3.1), 9, ("rien",)),
    "forge_fer": (fer.forge, 3, ("forge_enclume",)),
    "bas_fourneau": (fer.furnace, 4, ("rien",)),
    "paratonnerre": (fer.pylon, 5, ("rien",)),
    "cable_foudre": (fer.cable, 6, ("rien",), False),
    "chevalement": (fer.headframe, 7, ("rien",)),
    "wagonnet": (fer.wagon, 8, ("wagon_caisse", "wagon_minerai", "wagon_aimant")),
    "rails_fer": (fer.rails, 9, ("rien",)),
    "bouche_mine": (fer.mine_mouth, 10, ("rien",)),
    "gibet": (fer.gallows, 11, ("rien",)),
    "lampe_braise": (fer.lamp, 12, ("rien",)),
    "rigole_fonte": (fer.channel, 13, ("rien",)),
    "pont_tole": (fer.bridge, 14, ("rien",), False),
    "grand_fourneau": (collines.great_furnace, 15, ("rien",)),
    "muraille_fer": (collines.rampart, 16, ("rien",)),
    "roche_aimantee": (collines.lodestone, 17, ("aimant_bloc", "aimant_eclat")),
    "tas_scories": (collines.slag, 18, ("rien",)),
    "rocher_fer": (collines.rock, 19, ("rien",)),
    "euphorbe": (collines.euphorbia, 20, ("rien",)),
    "aloes": (collines.aloe, 21, ("rien",)),
    "arbre_foudroye": (collines.dead_tree, 22, ("rien",)),
    "ratelier": (collines.rack, 23, ("rien",)),
    "lingots": (collines.ingots, 24, ("rien",)),
    "porte_fer": (gate, 25, ("porte_coeur",)),
    "charrette_fer": (maisons_vent.cart, 26, ("rien",)),
    "jarres_fer": (maisons_vent.jars, 27, ("rien",)),
}

if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/collines")
    jeu_savanes.PALETTE = palette
    for key in sys.argv[1:] or PIECES:
        jeu_savanes.export(key, *PIECES[key])
