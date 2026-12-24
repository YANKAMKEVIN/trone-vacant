#!/usr/bin/env python3
"""Deux bots jouent les chapitres 3 et 4 dans la région (data/bot/chapitre3_region.json, chapitre4_region.json) : python3 tools/region/bots_source.py"""
import json
import os

import bots_savanes as outil
import source
from atelier import ROOT, write
from bots_foret import stop, via
from bots_terres import after, upto
from forme import curve

PLACE = source.PLACE


def walk(name, back=False, start=0, end=None):
    points = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(source.ROUTES[name][1])[::14]]
    return points[start:end][::-1 if back else 1]


def leg(points, act=(), choices=(), limit=900.0, place=PLACE, precision=0.5, **more):
    return {**outil.leg(points, act, choices, place=place, limit=limit, **more), "arrive_radius": precision}


OLD = {n: json.load(open(os.path.join(ROOT, f"data/bot/{n}.json"), encoding="utf-8")) for n in ("chapitre3", "chapitre4")}
GORGE = via(walk("gorge"), -83, 47)
PATH = walk("chemin")
SEE = lambda n: OLD["chapitre3"]["etapes"][n]
VARANS = via(via(walk("marais"), 99, 4), 86, -29)

if __name__ == "__main__":
    write("data/bot/chapitre3_region.json", {
        "_doc": "Écrit par tools/region/bots_source.py : le chapitre 3 dans la région, du rêve au saut de sept ans, avec les trois quêtes d'habitants et les deux combats facultatifs.",
        "expect_flags": OLD["chapitre3"]["expect_flags"], "timeout_s": 3000.0, "etapes": [
            leg([stop(-57, -31, 2), [-50, -40], [-45, -47]] + walk("bassin")[1:-1] + [stop(-45, -80, 2)] + walk("bassin", True)[1:] + [stop(-45, -44, 2), [-44, -40], stop(-36.8, -40, 2), [-45, -42], [-56, -34]] + walk("terrasses")[:4] + [stop(-92, -30, 2)] + after(walk("terrasses"), -94, -30)[1:3] + [stop(-105, -13, 2)]
                + [[-101, -23], [-97.4, -27.6], stop(-94.6, -28.4, 2), [-93, -31]] + walk("terrasses", True)[-4:] + [[-58, -28], [-58, -14]] + GORGE + [[-98, 93.4]], ["eau_1", "ruches_1", "rucher", "ruches_2"], [0]),
            SEE(6), leg([[-24, -31], stop(-21, -32)], ["porte_soins"]), SEE(8),
            leg([[-30, -33], [-38, -36], [-41, -39.6], stop(-36.8, -40), [-38, -36], [-50, -34], [-58, -24], [-58, -14]] + upto(walk("gorge"), -78, 32) + walk("fougeres")[:-1] + [stop(-58, 45)] + walk("fougeres", True) + upto(walk("gorge"), -78, 32)[::-1] + [[-58, -14], [-50, -20], [-38, -24], [-28, -30], stop(-21, -32)], ["eau_2", "fougeres", "porte_soins"]),
            SEE(12),
            leg([[-28, -30], [-32, -18]] + upto(PATH, -13, 9) + walk("source_cachee") + walk("source_cachee", True)[1:] + after(PATH, -8, 13) [:-10] + [stop(24, 14, 2)] + walk("guet") + [[46, -8], stop(44.5, -11, 2)] + walk("guet", True)[1:] + upto(PATH, 22, 15)[::-1][1:] + [stop(-35, -13, 1), stop(-34.6, -22.4, 2.0), [-34.5, -22.5], [-35, -22.5], [-35, -23.5], [-35.5, -23.5], [-35.5, -24], [-37.5, -24], [-37.5, -42.5], [-38, -42.5], [-38, -44.5], [-39, -44.5], [-39, -45], [-42.5, -45], [-42.5, -46.5]], ["cachette_A"], [1], precision=0.18),
            leg([stop(-57, -30, 2)], travel=False)]})
    write("data/bot/chapitre4_region.json", {
        "_doc": "Écrit par tools/region/bots_source.py : le chapitre 4 dans la région, du retour au départ, avec les trois quêtes de Kossa.",
        "expect_flags": OLD["chapitre4"]["expect_flags"] + ["region.source.rallume"], "timeout_s": 3000.0, "etapes": [
            leg([stop(-98, 94, 2)] + GORGE[::-1][1:] + [[-56, -22], [-50, -40], [-45, -47]] + walk("bassin")[1:-1] + [[-45, -80]]),
            leg([stop(97, 86, 2), stop(92.4, 84.8), [97, 84], stop(104, 84), stop(109.8, 78.8), stop(112.4, 74.4), [110, 70], stop(111.8, 65), [108, 74], [106, 80], stop(104.4, 77.8), [97, 80], [90, 76], stop(85.2, 71.8), [90, 64], stop(89.4, 58.4), [95, 54], stop(107.2, 50.8), [98, 50], stop(92.8, 48.6), [97, 47]]
                + upto(walk("marais"), 99, 8) + [[99, 4]] + walk("nim")[:2] + [stop(110.4, 14.8), stop(115.4, 15.2)] + walk("nim", True) + upto(walk("marais"), 98, 10)[::-1] + [[97.4, 49.6], stop(92.8, 48.6), [95, 54], [90, 62], [90, 76], stop(92, 84.4), [90, 76], [90, 62], [97, 50]] + VARANS + [[98, -52], [98, -55.4]],
                ["pirogue_1", "riz_1", "adjo", "riz_paniers", "villageois", "foyer_kossa", "mere_kossa", "cheffe_kossa", "riz_grenier", "nim_1", "nim", "pirogue", "nim_2", "pirogue_2"]),
            leg([[97, 49]]), OLD["chapitre4"]["etapes"][7], OLD["chapitre4"]["etapes"][8],
            leg([stop(-33.6, -9.6, 2)] + upto(PATH, -20, 5) + [stop(-14, 8.6, 2)] + upto(after(PATH, -8, 13), 20, 15) + [stop(24.6, 13, 2)] + upto(after(PATH, 28, 16), 33, 34) + [stop(33.6, 36, 3)] + upto(PATH, 34, 32)[::-1][1:] + [[-38, -18], [-45, -23]], [], [0]), leg([], place="savanes_region", travel=False)]})
