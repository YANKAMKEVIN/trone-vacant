"""Exporte les pièces du Grand Fleuve : python jeu_eau.py [pièce…] (module bpy). Même chaîne que [jeu_savanes.py]."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: F401  (donne mathutils aux modules suivants)
import eau
import eau_fleuve as fleuve
import jeu_savanes
import lieux_vent
import maisons_vent
import pieces

BASE = pieces.palette


def palette():
    m = eau.colors(BASE())
    for name, soft in (("mangrove", .5), ("papyrus", .8), ("filet", .25)):
        m[name]["souple"] = soft
    m["racine"]["fil"], m["racine"]["mousse"] = .3, "4f6a34"
    m["ambre"]["lueur"] = .6
    return m


PIECES = {
    "case_fleuve": (eau.stilt_house, 1, ("rien",)),
    "case_fleuve_bleue": (lambda m, rng: eau.stilt_house(m, rng, 2.7, "coque_bleue"), 2, ("rien",)),
    "case_fleuve_haute": (lambda m, rng: eau.stilt_house(m, rng, 2.6, "coque", True), 3, ("rien",)),
    "quai_rondins": (eau.quay, 4, ("rien",), False),
    "terrasse_eau": (eau.terrace, 5, ("rien",), False),
    "coeur_eau": (eau.water_heart, 6, ("coeur_perle_eau",)),
    "lampe_perle": (eau.lamp, 7, ("rien",)),
    "pirogue": (eau.canoe, 8, ("pirogue_",), False),
    "pirogue_royale": (eau.royal_barge, 9, ("rien",)),
    "sechoir_filets": (eau.net_rack, 10, ("rien",)),
    "bassin_sel": (eau.salt_pan, 11, ("rien",)),
    "tas_sel": (eau.salt_heap, 12, ("rien",)),
    "grenier_sel": (eau.salt_barn, 13, ("rien",)),
    "chaine_fleuve": (fleuve.chain, 14, ("rien",), False),
    "tour_chaine": (fleuve.chain_tower, 15, ("tour_oeil_eau",)),
    "pilier_chaine": (fleuve.chain_post, 16, ("rien",)),
    "maison_peage": (fleuve.toll_house, 17, ("rien",)),
    "vanne_fleuve": (fleuve.sluice, 18, ("rien",), False),
    "paletuvier": (lambda m, rng: fleuve.mangrove("paletuvier", m, rng), 19, ("rien",)),
    "paletuvier_b": (lambda m, rng: fleuve.mangrove("paletuvier_b", m, rng, 8.6, 11, 3.8), 20, ("rien",)),
    "papyrus": (fleuve.papyrus, 21, ("rien",)),
    "nenuphars": (fleuve.lilies, 22, ("rien",)),
    "galets_fleuve": (fleuve.river_rock, 23, ("rien",)),
    "roseliere": (fleuve.reeds, 24, ("rien",)),
    "porte_fleuve": (lieux_vent.gate, 25, ("porte_coeur",)),
    "etal_poisson": (lambda m, rng: lieux_vent.stall(m, rng, "indigo", "toile", "grains"), 26, ("rien",)),
    "jarres_fleuve": (maisons_vent.jars, 27, ("rien",)),
}

if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/fleuve")
    jeu_savanes.PALETTE = palette
    for key in sys.argv[1:] or PIECES:
        jeu_savanes.export(key, *PIECES[key])
