#!/usr/bin/env python3
"""Deux bots jouent le chapitre 9 dans la région (data/bot/chapitre9_region*.json) : python3 tools/region/bots_fleuve.py

chapitre9_region : Briser la chaîne, toutes les quêtes, les Vannes. chapitre9_region_racheter : Racheter le passage, l'histoire seule."""
import json
import os

import bots_savanes as outil
import fleuve
from atelier import ROOT, write
from bots_foret import stop, via
from forme import curve

PLACE = fleuve.PLACE


def walk(name, back=False, start=0, end=None, of=None):
    points = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve((of or fleuve.ROUTES)[name][1])[::14]]
    return points[start:end][::-1 if back else 1]


def leg(points, act=(), choices=(), limit=900.0, place=PLACE, **more):
    return outil.leg(points, act, choices, place=place, limit=limit, **more)


OLD = {n: json.load(open(os.path.join(ROOT, f"data/bot/{n}.json"), encoding="utf-8")) for n in ("chapitre9", "chapitre9_racheter")}
WAKE = [stop(0, 16, 1)]
TO_BOAT = [[4.4, 14.6], [8.4, 10.4], [17, 11.5]]
ROUND = [[-4, 13], [-7, 6], [-6, -1.6], [0, -2.4], [6, -1.4], [9, -.5]]  # la place, par l'ouest de la grande perle
PISTE = walk("piste")  # finit déjà à [0, 49] : le voyage doit viser le dernier point
MANGROVE = walk("mangrove")
SPLIT_R = min(range(len(MANGROVE)), key=lambda i: abs(MANGROVE[i][0] + 60) + abs(MANGROVE[i][1] - 12))
SPLIT_A = min(range(len(MANGROVE)), key=lambda i: abs(MANGROVE[i][0] + 92) + abs(MANGROVE[i][1] + 4))
ILES = via(walk("iles"), -54, -81)
GUE = [p for p in walk("gue") if p[1] < -72] + [[6.4, -67]]
PONTON = [[86, 12], [87, 3], [90, -8], [90.4, -18]]
FALLS = OLD["chapitre9"]["etapes"][-1]


def past(points, x, z, extra):
    """Un détour depuis le point du chemin le plus proche de (x, z), et retour."""
    k = min(range(len(points)), key=lambda i: 1e9 if isinstance(points[i], dict) else abs(points[i][0] - x) + abs(points[i][1] - z))
    return points[:k + 1] + extra + points[k:]


if __name__ == "__main__":
    write("data/bot/chapitre9_region.json", {
        "_doc": "Écrit par tools/region/bots_fleuve.py : le chapitre 9 dans la région, Briser la chaîne, avec toutes les quêtes et les Vannes.",
        "expect_flags": OLD["chapitre9"]["expect_flags"] + ["region.fleuve.rallume"], "timeout_s": 3000.0, "etapes": [
            leg(PISTE),
            leg(WAKE + [[-3, 14.4], stop(-5.3, 11.4), [-5.6, 6.4], stop(-4.8, 2.3), [-5.6, 6.4], [-3, 13]] + TO_BOAT + [stop(24.4, 16.5)], ["akwa", "sahko", "passeur"], [0]),
            leg(MANGROVE[:SPLIT_R + 1] + walk("royale") + [stop(-67.2, 34.6)] + walk("royale", True) + MANGROVE[SPLIT_R:SPLIT_A + 1] + walk("racines")[:-1] + [stop(-110.4, -9.4, 3)] + walk("racines", True) + MANGROVE[SPLIT_A:], ["pirogue_royale"]),
            leg(past(past(ILES, -80, -56, [stop(-84.5, -61.4)]), -70, -65, [stop(-69.8, -60.2)]) + past(GUE, -21, -98, [stop(-19.8, -99)]), ["fromager", "mere_akwa", "silure"]),
            leg(WAKE + ROUND + [[15, -5], [21, -8], stop(24.8, -11.2), [21, -8], [15, -5]] + ROUND[::-1] + [stop(4.1, 12.4)], ["fleuve", "dormir"]),
            leg([stop(-99, 74, 3)]),
            leg([[66, 29.6], [78, 32], stop(83.3, 33.1), [90, 36.4], stop(98.7, 39.3)], ["ndjock", "vannes"], [0]),
            leg(via(via(walk("digue"), 117, 62), 121, 86) + [[102.4, 112.4]]),
            leg([[90, 35], [86, 29], stop(84.3, 26)] + PONTON + [[90.6, -28], [96, -34], [102, -35], [109, -37]], ["depart"]),
            leg(WAKE + ROUND + [[15, -5], stop(23, -6.3), [15, -5], [9, -.5], [6, -1.4], [-1, -.6], stop(-4.7, 1.9, 3)], ["ekwalla", "etonde"]), FALLS]})
    write("data/bot/chapitre9_region_racheter.json", {
        "_doc": "Écrit par tools/region/bots_fleuve.py : le chapitre 9 dans la région, Racheter le passage, l'histoire seule.",
        "expect_flags": OLD["chapitre9_racheter"]["expect_flags"] + ["region.fleuve.rallume"], "timeout_s": 3000.0, "etapes": [
            leg(PISTE), leg(WAKE + TO_BOAT + [stop(24.4, 16.5)], ["passeur"], [0]), leg(MANGROVE), leg(ILES + GUE),
            leg(WAKE + [stop(4.1, 12.4)], ["dormir"]), leg([stop(-99, 74, 3)]),
            leg([[66, 29.6], [78, 32], stop(84.2, 26.1)], ["depart"], [1]),
            leg(PONTON + [[90.8, -28], [91, -34], [91, -41]]), next(e for e in OLD["chapitre9_racheter"]["etapes"] if e["place"] == "salle_peage"),
            leg(WAKE + [[-4, 13], [-5.8, 7], stop(-4.9, 2.4, 3)], ["etonde"]), FALLS]})
