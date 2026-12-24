#!/usr/bin/env python3
"""Deux bots jouent le chapitre 7 dans la région (data/bot/chapitre7_region*.json) : python3 tools/region/bots_collines.py

chapitre7_region : la Lame fêlée, toutes les quêtes, la cache, le registre. chapitre7_region_fourneau : le Fourneau éteint, depuis le soir du choix."""
import json
import math
import os

import bots_savanes as outil
import collines
from atelier import ROOT, write
from bots_foret import stop, via
from forme import curve
from recit_collines import MOUTH, PIT

PLACE = collines.PLACE


def walk(name, back=False, start=0, end=None):
    points = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(collines.ROUTES[name][1])[::14]]
    return points[start:end][::-1 if back else 1]


def leg(points, act=(), choices=(), limit=900.0, place=PLACE, **more):
    return outil.leg(points, act, choices, place=place, limit=limit, **more)


def pit():
    """La spirale, par le centre exact de chaque combat."""
    points = [p for p in walk("mines") if p[0] > 60]
    for t in (.2, .52, .8):
        points = via(points, *PIT(t))
    return points


OLD = json.load(open(os.path.join(ROOT, "data/bot/chapitre7.json"), encoding="utf-8"))
OLD_FIRE = json.load(open(os.path.join(ROOT, "data/bot/chapitre7_fourneau.json"), encoding="utf-8"))
inside = lambda source, place: next(e for e in source["etapes"] if e["place"] == place)
CX, CZ = collines.CX, collines.CZ
def crest():
    """La montée, avec une pause devant l'herbe de cendre et le minerai (le robot n'agit qu'arrêté)."""
    points = walk("crete")
    for x, z in ((-67.8, -25.2), (-90, -37.9)):
        far = lambda p: math.hypot(p[0] - x, p[1] - z)
        k = min(range(1, len(points)), key=lambda i: far(points[i - 1]) + far(points[i]) - math.dist(points[i - 1], points[i]))
        points = points[:k] + [points[k - 1 if far(points[k - 1]) < far(points[k]) else k], [x, z]] + points[k:]
    result = [stop(*p) if p in ([-67.8, -25.2], [-90, -37.9]) else p for p in points[:-1]]
    index = next(i for i, p in enumerate(result) if isinstance(p, dict) and p.get("position") == [-67.8, -25.2])
    result.insert(index, [-69.8, -24.2])  # Revenir face à l’herbe, pas dos au bouton.
    return result + [[-117, -13]]


CREST = crest()
NORTH = [[5.4, -12], [5.4, -20], [0, -26]] + walk("fourneau") + [[0, -76], [0, -84]]
DOOR = [[0, -94], [0, -99.8]]
END = {"place": PLACE, "waypoints": [stop(3, 9.4, 5), [4, 11]], "timeout_s": 240.0, "stuck_s": 60.0}

if __name__ == "__main__":
    write("data/bot/chapitre7_region.json", {
        "_doc": "Écrit par tools/region/bots_collines.py : le chapitre 7 dans la région, voie de la Lame fêlée, avec les trois quêtes, la cache, la plaque et le registre.",
        "expect_flags": OLD["expect_flags"] + ["region.collines.rallume"], "timeout_s": 3000.0, "etapes": [
            leg(via(via(walk("piste"), 28, 116), -19, 84) + [[0, 38]]), leg([]),
            leg(pit() + [stop(CX - 6.1, CZ + 5.2, 2), [CX, CZ + 1], [CX, CZ - 4], MOUTH], ["eboulement", "mine_profonde"]),
            inside(OLD, "mine_profonde"),
            leg(CREST, ["herbe", "minerai"]),
            leg([], choices=[0]),
            leg([[-4.5, -5], [-9, -3], stop(-15.4, -4.2), [-9, -3], stop(-4.4, -7.3), [0, -6], stop(4.4, -7.3, 4)] + NORTH + [[0, -88], stop(-4.9, -89.6), stop(-10.2, -91), [-4, -92]] + DOOR,
                ["reserve", "doyen", "depart", "plaque", "registre", "grande_porte"], [0]),
            inside(OLD, "coeur_fourneau"), inside(OLD, "chambre_foudre"), END]})
    write("data/bot/chapitre7_region_fourneau.json", {
        "_doc": "Écrit par tools/region/bots_collines.py : la voie du Fourneau éteint dans la région, depuis le soir du choix.",
        "expect_flags": OLD_FIRE["expect_flags"] + ["region.collines.rallume"], "timeout_s": 1800.0, "etapes": [
            leg([], choices=[1]), leg([[2, -6], stop(4.4, -7.3, 4)] + NORTH + DOOR, ["depart", "grande_porte"]),
            inside(OLD_FIRE, "coeur_fourneau"), inside(OLD_FIRE, "chambre_foudre"), END]})
