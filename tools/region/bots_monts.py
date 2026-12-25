#!/usr/bin/env python3
"""Deux bots jouent les chapitres 1 et 2 dans la région (data/bot/chapitre1_region.json, chapitre2_region.json) : python3 tools/region/bots_monts.py"""
import json
import os

import bots_savanes as outil
import monts
from atelier import ROOT, write
from bots_foret import stop, via
from bots_terres import after, upto
from forme import curve

PLACE = monts.PLACE


def walk(name, back=False, start=0, end=None):
    points = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(monts.ROUTES[name][1])[::14]]
    return points[start:end][::-1 if back else 1]


def leg(points, act=(), choices=(), limit=900.0, place=PLACE, **more):
    return outil.leg(points, act, choices, place=place, limit=limit, **more)


OLD = {n: json.load(open(os.path.join(ROOT, f"data/bot/{n}.json"), encoding="utf-8")) for n in ("chapitre1", "chapitre2")}
CLIMB = upto(walk("sentier"), 0, 52) + [[0, 45.6]]
WOOD = [[-14, 17], [-23, 16.8], [-36, 19.6]] + after(via(via(walk("foret"), -64, 30), -93, 38), -44, 24)
HOME = [stop(0, 22, 1)]

if __name__ == "__main__":
    write("data/bot/chapitre1_region.json", {
        "_doc": "Écrit par tools/region/bots_monts.py : le chapitre 1 dans la région, de la montée de nuit au saut de sept ans.",
        "expect_flags": OLD["chapitre1"]["expect_flags"] + ["region.monts.rallume"], "timeout_s": 2400.0, "etapes": [
            leg(CLIMB), OLD["chapitre1"]["etapes"][1], leg([[35, 13]]),
            leg([[14, 17], stop(0, 20, 2)] + upto(WOOD, -110, 13) + [[-111.8, 4]]), leg(HOME, [], [0]),
            leg([[0, -56], stop(0, -61, 2), [2.4, -65], stop(4.2, -68.2, 2)], ["veine", "inscription"]), leg(HOME),
            leg([[-36, 19.6]] + upto(after(WOOD, -44, 24), -100, 32) + [[-103, 27.6]]), leg([[27, -15.4]]), {**leg([]), "attendre_voyage": False}]})
    write("data/bot/chapitre2_region.json", {
        "_doc": "Écrit par tools/region/bots_monts.py : le chapitre 2 dans la région, du retour au départ des Monts.",
        "expect_flags": OLD["chapitre2"]["expect_flags"], "timeout_s": 3000.0, "etapes": [
            leg(via(via(CLIMB, 14, 104), -10, 81)),
            leg([stop(35.6, 13, 2), [22, 15], stop(0, 20, 3), [14, 15], [32, 12.4], [44, 9]] + walk("cretes")[:-1] + [[85, -105]]),
            leg(HOME),
            leg(walk("forge")[-4:] + [stop(-79.2, -77.6, 1), [-84, -78], [-97, -87], stop(-105, -93, 2), [-97, -87], [-84, -78], [-74, -86], [-63, -97], stop(-57.2, -103.2, 2), [-63, -97], [-74, -86]] + walk("forge", True)[:8] + walk("ravine_s") + [stop(-51.3, -34.8, 2)] + walk("ravine_s", True)
                + after(walk("forge"), -44, -46)[1:-1] + [[-78, -75.6]], ["charbon_1", "charbon_2", "charbon_3", "ngando_feu"]),
            leg([stop(0, -51.4, 1)] + walk("cercle", True)[1:] + [[8, 14], stop(0, 21, 3), [5, 17], stop(8, 13.6, 3), [0, 12], stop(-8.2, 14, 6), [-6, 9], stop(-3.8, 4.6, 3)], ["ela_veille", "tidiane_1", "tidiane_2", "tidiane_3", "sekou_veille"], [0]),
            leg(after(via(via(walk("passe"), 86, 66), 98, 91), 60, 28)[:-4] + [[105.6, 104]], [], [0]),
            leg(HOME), leg([[108, 131]]), OLD["chapitre2"]["etapes"][11]]})
