#!/usr/bin/env python3
"""Deux bots jouent le chapitre 8 dans la région (data/bot/chapitre8_region*.json).

    python3 tools/region/bots_foret.py

chapitre8_region : l'histoire seule, le bois sacré, par la montée. chapitre8_region_paix : toutes les quêtes, la source rendue, une arche
empruntée, la clairière. À lancer avec --depart=<nom>."""
import json
import os

import foret
from forme import curve

import bots_savanes as outil

PLACE = "foret_region"


def walk(name, back=False, start=0, end=None):
    points = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(foret.ROUTES[name][1])[::14]]
    return points[start:end][::-1 if back else 1]


def stop(x, z, wait=1.5):
    return {"position": [x, z], "attendre": wait}


def leg(points, act=(), choices=(), limit=900.0, **more):
    return outil.leg(points, act, choices, place=PLACE, limit=limit, **more)


def near(points, x, z):
    return min(range(len(points)), key=lambda i: abs(points[i][0] - x) + abs(points[i][1] - z)) + 1


def via(points, x, z):
    """Passe exactement par (x, z) : le centre d'un combat."""
    k = near(points, x, z)
    return points[:k] + [[x, z]] + points[k:]


LISIERE = walk("lisiere")
ARRIVEE = LISIERE + [stop(0, 38.5, 3), [2, 30], [3, 16], [9.6, 2], [9, -8]]
EKOBO = [stop(8.7, -13.4)]
SOIR = [stop(-5.6, 9.9, 3)]
TO_EAST = [[2, 14], [9.6, 3], [20, 3], [32, 3]]
FROM_EAST = [[32, 3], [20, 3], [10, 3]]
COUVERT = via(walk("couvert"), 62, 6.4)
CAMP = [[108, -22]]
CAMP_OUT = [[110, -22.6], [104, -19]]
FROMAGER = walk("fromager")
TO_WEST = [[-4, 9], [-9, 4], [-20, -1], [-34, 1]]
RAVIN = walk("ravin")
CONSEIL = [stop(3, 9, 4)]
BASE = ["chapitre8.fini", "ch8.etape=fin", "ch9.etape", "deblocage.voie.lien", "deblocage.etreinte", "province.foret_racines", "combat.singes", "combat.fourmis", "combat.yande",
        "combat.traqueurs", "combat.serpents", "combat.couleuvre", "combat.poste", "combat.bakary", "bakary_promesse", "yande.compagne", "acte.foret_racines.zoa_vaincu"]


def write(name, doc, legs, flags, limit):
    json.dump({"_doc": "Écrit par tools/region/bots_foret.py : " + doc, "etapes": legs, "timeout_s": limit, "expect_flags": BASE + flags},
              open(os.path.join(foret.ROOT, f"data/bot/{name}.json"), "w", encoding="utf-8"), ensure_ascii=False)


END = [leg([]), leg([]), {"place": "fleuve_region", "waypoints": [], "timeout_s": 90.0}]
if __name__ == "__main__":
    write("chapitre8_region", "l'histoire seule, par le bois sacré.", [
        leg(ARRIVEE + EKOBO, ["ma_ekobo"]), leg(SOIR, ["enfant"]),
        leg(TO_EAST + COUVERT + CAMP + [stop(112.0, -23.4, 3)], ["blesses"]),
        leg(CAMP_OUT + walk("couvert", True)[:-2] + FROMAGER + [[96, 57], [99, 66], stop(100.9, 73.5, 3), [99, 66], [96, 57]] + walk("fromager", True) + walk("couvert", True, end=2) + FROM_EAST + CONSEIL,
            ["arche"], [0]),
        leg([], travel=True),
        leg(TO_WEST + RAVIN + [stop(-117, -29, 2)] + walk("ravin", True) + [[-34, 1], [-20, -3], [-9, -12], [-3, -22], [0, -29]] + walk("montee") + walk("bois")),
        *END], ["ch8.choix=bois", "combat.torches_bas", "combat.archers_haut", "combat.zoa", "acte.foret_racines.yande_recrutee"], 2400.0)
    write("chapitre8_region_paix", "toutes les quêtes, la source rendue, une arche, la clairière.", [
        leg(ARRIVEE + EKOBO, ["ma_ekobo"]), leg(SOIR, ["enfant"]),
        leg([[-9, 14], [-13, 21], [-18, 33], [-26, 39.6], stop(-32.4, 44.2), [-26, 39.6], [-18, 33], [-13, 21], [-4, 14]] + TO_EAST + COUVERT + CAMP + [stop(112.0, -23.4, 3)], ["gue", "blesses"]),
        leg([stop(110.9, -27.4), stop(116.7, -29.6), stop(121.4, -29.6), [114, -26]] + CAMP_OUT + walk("couvert", True)[:-2] + FROMAGER
            + [[96, 57], [99, 66], stop(100.9, 73.5, 3), [98, 69], stop(96.4, 67.4), [94, 72], stop(92.6, 76.5), [96, 70], stop(100.9, 73.5, 2), [-16, -24], [-20, -8], [-9, 4]] + CONSEIL,
            ["guerisseuse", "kassoum", "guet", "arche", "gardien", "autel", "chemin_fromager"], [1, 0, 1]),
        leg([], travel=True),
        leg([stop(-5.6, 9.9), [-9, 4], stop(-18.2, 1.6), [-20, -1], [-34, 1]] + RAVIN[:near(RAVIN, -70, 4)] + [stop(-71, 8.3)] + RAVIN[near(RAVIN, -70, 4):] + [stop(-117, -29, 2), [-124, -28], [-127, -23.5], stop(-129.6, -22.3, 6), [-127, -23.5], [-124, -31], stop(-118.2, -38.5, 2),
             [-17, -23], [-12, -24], [-3, -26], [0, -31]] + walk("montee") + walk("clairiere"),
            ["enfant_nuit", "jarres", "ecorces", "barrage", "chemin_ravin"], [0]),
        *END], ["ch8.choix=paix", "combat.archers_bas", "combat.torches_haut", "combat.zoa_leurre", "ch8.leurre", "quete.oreille=finie", "quete.blesses=finie", "combat.betes_nuit", "quete.racines=finie",
                "secret.foret_01", "peur.foret_racines.soupcon", "ch8.source=liberee", "combat.barrage", "serment.foret_racines=jure", "ch8.aveu", "region.foret.rallume"], 3000.0)
