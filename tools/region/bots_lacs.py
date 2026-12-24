#!/usr/bin/env python3
"""Deux bots jouent le chapitre 6 dans la région (data/bot/chapitre6_region*.json) : python3 tools/region/bots_lacs.py

chapitre6_region : la Brume, les quatre quêtes d'habitants, l'entrée Voilée du camp. chapitre6_region_jour : le Jour, l'histoire seule, l'assaut."""
import json
import os

import bots_savanes as outil
import lacs
from atelier import ROOT, write
from bots_fleuve import past
from bots_foret import stop, via
from bots_terres import after, upto
from forme import curve

PLACE = lacs.PLACE


def walk(name, back=False, start=0, end=None, of=None):
    points = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve((of or lacs.ROUTES)[name][1])[::14]]
    return points[start:end][::-1 if back else 1]


def leg(points, act=(), choices=(), limit=900.0, place=PLACE, **more):
    return outil.leg(points, act, choices, place=place, limit=limit, **more)


OLD = {n: json.load(open(os.path.join(ROOT, f"data/bot/{n}.json"), encoding="utf-8")) for n in ("chapitre6", "chapitre6_jour")}
CHENAL = via(via(walk("chenal"), 17, 111), -13, 82)[:-1] + [[0, 44.6]]
CARE = [stop(8.2, 8.8)]
CLIMB = after(via(via(walk("terrasses"), 84, 9.4), 94, -14), 51, 7)
DOWN = [[109, -44], [115, -50], [118.6, -55.6]] + after(walk("descente"), 122, -70)
VEIL = [[97, -94], stop(92, -96, 1), [84, -98], [74, -97], [62, -101.4], [56, -103]]
RAFT = [[45, -104], [35, -102.4], [31, -101], [23, -98.4], [10, -95.4]]
WELLS = [[3, -98], [-3, -98.6]]
HOME = [[-9, -98], [-15, -89], [-12.4, -77], [-11.6, -74.6]]
PIER = [[-14, -12], [-19, -13], [-26, -18], [-32, -23]]
OUT = [[-15, -11], [-7, -11], [-1, -15], stop(0, -20.4)]
ASSAULT = [[-65, -16], [-71.6, -29], [-75, -34.6], [-80, -41], [-90.4, -48]]
HILL = via(via(via(walk("colonne"), -122, -77), -113, -117.5), -77, -109)[:-1] + [[-83, -96]]

if __name__ == "__main__":
    write("data/bot/chapitre6_region.json", {
        "_doc": "Écrit par tools/region/bots_lacs.py : le chapitre 6 dans la région, la Brume, avec les quatre quêtes d'habitants.",
        "expect_flags": OLD["chapitre6"]["expect_flags"] + ["region.lacs.rallume"], "timeout_s": 3000.0, "etapes": [
            leg(CHENAL),
            leg([stop(0, 18, 1), [6, 17], [14, 19], [19, 19.6], stop(21.8, 21.6), [19, 19.6], [14, 19], [4, 16.4], [-6.4, 17], stop(-13, 13.8), [-6.4, 17], [4, 16.4], [6, 9], [7, 1], [11, -5], stop(16, -8), [11, -5], [7, 1], [6, 7]] + CARE, ["passeur_1", "remedes_1", "grenier_q1", "bintou"]),
            leg(past(past(CLIMB, 112, 6, [[115, 8], stop(119.2, 10.4)]), 93, -38, [[91.6, -38.4], [88, -40.4], stop(84.8, -42.6), [88, -40.4], [91.6, -38.4]])[:-1] + [[102, -41.4]] + DOWN + VEIL + RAFT + WELLS + [[-9, -99], [-20, -106], [-27, -106], [-34, -104], stop(-38.6, -101.6), [-34, -104], [-20, -106]] + HOME, ["semences", "remedes", "voile_exploration", "pirogue"]),
            leg([stop(-11, -9.6, 1)] + PIER, [], [0]),
            leg([stop(-11, -9.6, 1), [-4, -9], stop(4, -7.8), [-2, -4], [-5, 2], [-3.6, 17], stop(-9.6, 20.6), [-3.6, 17], [4, 16.4], [14, 19], stop(21.8, 21.6), [27, 27], stop(29.2, 28.4), [27, 27], [19, 19.6], [4, 16.4], [-6.4, 17], stop(-13, 13.8), [-6.4, 17], [4, 16.4], [7, 1], [11, -5], stop(16, -8), [11, -5], [2, -5], [-6, -8], stop(-7.4, -13.2)] + PIER[:2]
                + [stop(-23.6, -16.6), [-26, -18], [-32, -23], stop(-34.8, -25), [-32, -23]] + PIER[::-1][1:] + [[-8, -8], [-5, -1], stop(-9.8, 1.8), [-5, -1], [2, -5], [11, -5], stop(19, -9), stop(14, -6), [8, -8], [2, -13], stop(0, -20.4)],
                ["cache_1", "cache_a", "passeur_2", "pecheur", "remedes_2", "grenier_q2", "tunique", "cache_b", "lampe", "nanga", "cache_c", "cache_voile", "depart_camp"]),
            leg([stop(-62, -11.6, 1), [-65, -16]] + [stop(-78, -19.6, 1)] + after(walk("roseaux"), -84, -21)[:-1] + [[-100.8, -47], [-92, -48.6], [-97, -57]] + HILL, ["voile_exploration"], [0, 0]),
            leg([stop(-11, -9.6, 1)] + PIER, travel=False)]})
    write("data/bot/chapitre6_region_jour.json", {
        "_doc": "Écrit par tools/region/bots_lacs.py : le chapitre 6 dans la région, le Jour, l'histoire seule, l'assaut du camp.",
        "expect_flags": OLD["chapitre6_jour"]["expect_flags"] + ["region.lacs.rallume"], "timeout_s": 3000.0, "etapes": [
            leg(CHENAL), leg([stop(0, 18, 1), [4, 16.4], [6, 11]] + CARE, ["bintou"]), leg(CLIMB[:-1] + [[102, -41.4]] + DOWN + VEIL + RAFT + WELLS + HOME, ["voile_exploration"]), leg([stop(-11, -9.6, 1)] + PIER, [], [1]),
            leg([stop(-11, -9.6, 1)] + OUT[1:], ["depart_camp"]), leg([stop(-62, -11.6, 1)] + ASSAULT + [[-97, -57]] + HILL, [], [0, 0]), leg([stop(-11, -9.6, 1)] + PIER, travel=False)]})
