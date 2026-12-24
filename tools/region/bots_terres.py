#!/usr/bin/env python3
"""Deux bots jouent le chapitre 10 dans la région (data/bot/chapitre10_region*.json) : python3 tools/region/bots_terres.py

chapitre10_region : l'Hospitalité, toutes les quêtes, la parole double, le fort par la porte. chapitre10_region_renvoi : le Renvoi, l'histoire
seule, le fort par la falaise."""
import json
import math
import os

import bots_savanes as outil
import terres
from atelier import ROOT, write
from bots_fleuve import past
from bots_foret import stop, via
from forme import curve

PLACE = terres.PLACE


def walk(name, back=False, start=0, end=None):
    points = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(terres.ROUTES[name][1])[::14]]
    return points[start:end][::-1 if back else 1]


def leg(points, act=(), choices=(), limit=900.0, place=PLACE, **more):
    return outil.leg(points, act, choices, place=place, limit=limit, **more)


def after(points, x, z):
    """La suite d'un chemin, depuis son point le plus proche de (x, z)."""
    k = min(range(len(points)), key=lambda i: abs(points[i][0] - x) + abs(points[i][1] - z))
    return points[k:]


OLD = {n: json.load(open(os.path.join(ROOT, f"data/bot/{n}.json"), encoding="utf-8")) for n in ("chapitre10", "chapitre10_renvoi")}
CLIMB = via(via(walk("sentier"), 27, 113), -11, 86)[:-1] + [[0, 41.6]]
WAKE = [stop(0, 20, 1)]
DOOR = WAKE + [[1, 12], [9, 7.6], [16, 4.6], stop(23, 4.4)]
MEADOW = [[106, 42], [107.6, 49]]
CARE = [[104, 38], [107, 45], stop(111.4, 50)]
SHEEP = via([[113, -17], [109, -23]], 104, -28)
RIDGE = [[-34, 4]] + after(walk("cretes"), -39, 4)
RAMP = [p for p in walk("falaises") if p[1] < -55]
NORTH = walk("aigles")[1:] + [[13, -80]]
DOWN = [[3, -74], [0, -65.4]]
GATE = [[1.4, -4], [1.2, -13], stop(-.2, -19.4)]
STONE = [stop(0, -79.9)]


def upto(points, x, z):
    k = min(range(len(points)), key=lambda i: abs(points[i][0] - x) + abs(points[i][1] - z))
    return points[:k + 1]


def far(points):
    """Sans les points déjà dans l'entrée de la tour : le voyage doit clore l'étape."""
    return [p for p in points if math.dist(p, (-70, -95.6)) > 5.4]


if __name__ == "__main__":
    beacon = past(RIDGE, -98, 12, [[-101, 13.6], stop(-103.6, 16.2), [-101, 13.6]])
    court = [[-108, -44], [-97.6, -54.2], [-93, -59.5], [-88, -67], [-85.5, -70.6], [-83.4, -72]]
    write("data/bot/chapitre10_region.json", {
        "_doc": "Écrit par tools/region/bots_terres.py : le chapitre 10 dans la région, l'Hospitalité, avec toutes les quêtes et la parole double.",
        "expect_flags": OLD["chapitre10"]["expect_flags"] + ["region.terres.rallume"], "timeout_s": 3000.0, "etapes": [
            leg(CLIMB), leg(DOOR, ["porte"]),
            leg(CARE + [[107, 55], stop(103.2, 60.2), [102, 56], [95, 56]] + walk("colline")[1:-1] + [stop(80.6, 58)] + walk("colline", True) + [[107, 57], stop(111.6, 62.4), [108, 56], [111, 49], stop(118.2, 45.2)], ["soigner", "bilong", "colline", "veuve", "depart_vallee"], [1]),
            leg(SHEEP + [[97, -30], stop(91.2, -28.2), [93.6, -33], [93, -38.5], [88, -48]], ["berger"]),
            leg(via([[87, -53]] + RAMP, 84, -61) + [[57, -96], [51.6, -97], [57, -98], [61, -104], stop(63.4, -107.8), [61, -104], [56, -97.6]] + NORTH + [[9.6, -76.6], stop(10, -75.4), [5, -76]] + STONE
                + [stop(3.2, -80.2), [0, -77], [-7, -81], stop(-11.4, -84.6), [-7, -80]] + DOWN, ["cavalier", "cairn", "pierre", "secret", "feu_1"]),
            leg([stop(0, 12, 1), [-1, 6], stop(-4, 2.6, 2), stop(-3.8, 2.4, 2), [0, -2], [2, -9], stop(5.6, -13.4), [2, -9], [-2, -4], [-7, -2], stop(-10.6, -2.4)], ["mvondo", "vision", "frere", "tour"], [0, 0]),
            OLD["chapitre10"]["etapes"][7], leg([[-8, 2], [-6, 7], stop(-6.8, 10)], ["ayissi"]), leg([stop(0, -75, 1)]),
            leg([stop(0, 13, 1), [-2, 4]] + GATE, ["depart"], [0]),
            leg(beacon + court + [[-90, -76], stop(-93.4, -77), [-90, -76]] + far(walk("tour")[1:]) + [[-70, -95.6]], ["feu_2", "feu_3"]),
            leg(WAKE + [[0, 10], [-2, 5], stop(-4, 2.4, 3)], ["serment_ayissi"]), OLD["chapitre10"]["etapes"][15]]})
    write("data/bot/chapitre10_region_renvoi.json", {
        "_doc": "Écrit par tools/region/bots_terres.py : le chapitre 10 dans la région, le Renvoi, l'histoire seule, le fort par la falaise.",
        "expect_flags": OLD["chapitre10_renvoi"]["expect_flags"] + ["region.terres.rallume"], "timeout_s": 3000.0, "etapes": [
            leg(CLIMB), leg(DOOR, ["porte"]), leg(CARE + [stop(118.2, 45.2)], ["soigner", "depart_vallee"], [0]),
            leg(SHEEP + [[98, -33], [93, -38.5], [88, -48]]), leg(via([[87, -53]] + RAMP, 84, -61) + [[57, -96], [51.6, -97]] + NORTH + [[5, -77]] + STONE + DOWN, ["pierre"]),
            leg([stop(0, 12, 1), [-1, 6], stop(-4, 2.6, 2)] + GATE, ["mvondo", "depart"], [1, 1]),
            leg(upto(RIDGE, -118, -24) + far(via(via(walk("falaise_fort"), -125, -46), -117, -80)) + [[-70, -95.6]]),
            leg(WAKE + [[0, 10], [-2, 5], stop(-4, 2.4, 3)], ["serment_mvondo"]), OLD["chapitre10_renvoi"]["etapes"][11]]})
