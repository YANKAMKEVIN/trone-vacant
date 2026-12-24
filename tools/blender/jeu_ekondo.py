"""Exporte les pièces d'Ekondo : python jeu_ekondo.py [pièce…] (module bpy). Même chaîne que [jeu_savanes.py]."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: F401  (donne mathutils aux modules suivants)
import ekondo as roi
import ekondo_ville as ville
import jeu_savanes
import pieces

BASE = pieces.palette


def palette():
    m = roi.colors(BASE())
    for name, soft in (("feuille", .14), ("fleur", .1), ("pourpre", .08)):
        m[name]["souple"] = soft
    m["ambre"]["lueur"] = .7
    return m


NONE = ("rien",)
PIECES = {
    "rempart": (roi.wall, 1, NONE), "tour_rempart": (roi.tower, 2, NONE), "porte_ekondo": (roi.gatehouse, 3, NONE), "maison_ekondo": (roi.house, 4, NONE), "maison_ekondo_claire": (lambda m, rng: roi.house(m, rng, 2.5, 2.8, 2.7, "terre_claire"), 5, NONE),
    "maison_ekondo_haute": (lambda m, rng: roi.house(m, rng, 3.0, 3.0, 3.2, "terre", True), 6, NONE), "maison_arcades": (roi.long_house, 7, NONE), "palais_ekondo": (roi.palace, 8, NONE), "anneau_ekondo": (roi.crown, 9, ("anneau_",), False),
    "grande_roue": (ville.water_wheel, 10, NONE), "monolithe": (ville.monolith, 11, NONE), "arche_rois": (ville.stone_arch, 12, NONE), "etal_ekondo": (ville.market_stall, 13, NONE), "jardin_suspendu": (ville.planter, 14, NONE), "lanterne_ekondo": (ville.lantern, 15, NONE),
    "banniere_palais": (ville.glyph_banner, 16, NONE), "volee_royale": (ville.grand_steps, 17, NONE), "cuves_teinture": (ville.dye_vats, 18, NONE), "etendoir": (ville.drying_cloth, 19, NONE), "parapet_ekondo": (ville.parapet, 20, NONE),
    "palmier_royal": (ville.palm, 21, NONE), "vasque_feu": (ville.fire_bowl, 22, NONE), "grand_tambour": (ville.great_drum, 23, NONE),
}

if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/capitale")
    jeu_savanes.PALETTE = palette
    for key in sys.argv[1:] or PIECES:
        jeu_savanes.export(key, *PIECES[key])
