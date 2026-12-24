"""Exporte les pièces de la Forêt des Racines pour le jeu : python jeu_foret.py [pièce…] (module bpy).

Même chaîne que [jeu_savanes.py] : trois finesses, couleur et occlusion dans les sommets. En plus, l'alpha du sommet dit la souplesse :
sous 1, la feuille ondule au vent et laisse passer la lumière (`game/world/wind_kit.gdshader`)."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # avant mathutils

import foret
import foret_jeu as f
import jeu_savanes
import pieces

SOUPLES = {"canopee": .55, "fougere": .7, "taro": .7, "liane": .45, "ombrage": .3}


def palette():
    m = foret.colors(pieces.palette())
    m["liane"] = pieces.painted("liane", "3f4a22", "7a7440", .9, 3)
    m["ombrage"] = pieces.painted("ombrage", "152b12", "35521f", 1.0, .9)
    for name, value in SOUPLES.items():
        m[name]["souple"] = value
    m["tronc"]["fil"], m["tronc"]["mousse"] = .16, "55702c"
    m["champignon"]["lueur"], m["voile"]["lueur"] = .22, .30
    for name, color in (("champignon", "58b8a4"), ("voile", "2fb3a2"), ("seve", "10b09c")):
        m[name]["sombre"] = m[name]["clair"] = color
    return m


def rooted(build):
    """La forêt n'a pas de machines : aucun nœud mobile, tout est posé dans le repère de la pièce."""
    def run(m, rng):
        build(m, rng)
        bpy.context.view_layer.update()
        for ob in [o for o in bpy.context.scene.objects if o.type != "EMPTY" and o.parent]:
            world = ob.matrix_world.copy()
            ob.parent = None
            ob.matrix_world = world
        for ob in [o for o in bpy.context.scene.objects if o.type == "EMPTY"]:
            bpy.data.objects.remove(ob)
    return run


PIECES = {
    "fromager": (lambda m, rng: f.tree("fromager", m, rng, 8, 10.5), 1, ("rien",)),
    "fromager_b": (lambda m, rng: f.tree("fromager_b", m, rng, 7, 9.5), 2, ("rien",)),
    "fromager_c": (lambda m, rng: f.tree("fromager_c", m, rng, 9, 11.5), 3, ("rien",)),
    "arbre_conseil": (f.council, 4, ("rien",)),
    "vieux_fromager": (lambda m, rng: f.tree("vieux_fromager", m, rng, 12, 19.0, (range(9), 13.0)), 5, ("rien",)),
    "case_racine": (lambda m, rng: foret.hut("case", m, rng, (0, 0, 0), 0), 6, ("rien",)),
    "arche_racine": (lambda m, rng: foret.arch("arche", m, (0, 0, 0), 0, 1.35), 7, ("rien",)),
    "grenier_cabosse": (f.pod_tree, 8, ("rien",)),
    "lampe_calebasse": (f.lamp, 9, ("rien",)),
    "passerelle": (f.walkway, 10, ("rien",), False),
    "pont_racines": (f.root_bridge, 11, ("rien",), False),
    "abri_feuilles": (f.shelter, 12, ("rien",)),
    "barrage": (f.dam, 13, ("rien",)),
    "perchoir_calao": (f.hornbill_tower, 14, ("rien",)),
    "gardien_sacre": (f.sacred_post, 15, ("rien",)),
    "souche_brulee": (f.burnt, 16, ("rien",)),
    "racine_terre": (f.surface_root, 17, ("rien",)),
    "tronc_couche": (f.fallen, 18, ("rien",)),
    "rocher_mousse": (f.mossy_rock, 19, ("rien",)),
    "champignons": (f.mushrooms, 20, ("rien",)),
    "fougere": (f.fern, 21, ("rien",)),
    "taro": (lambda m, rng: foret.taro("taro", m, rng), 22, ("rien",)),
    "jeune_arbre": (f.sapling, 23, ("rien",)),
}

if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/foret")
    jeu_savanes.PALETTE = palette
    for key in sys.argv[1:] or PIECES:
        jeu_savanes.export(key, rooted(PIECES[key][0]), *PIECES[key][1:])
