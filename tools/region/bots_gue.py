#!/usr/bin/env python3
"""Deux bots jouent les chapitres 11 et 12 dans la région (data/bot/chapitre11_region.json, chapitre12_region.json) : python3 tools/region/bots_gue.py"""
import json
import os

import bots_savanes as outil
import gue
import capitale
from atelier import ROOT, write
from bots_foret import stop, via
from bots_terres import after, upto
from forme import curve

PLACE = gue.PLACE


def walk(name, back=False):
    return [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(gue.ROUTES[name][1])[::14]][::-1 if back else 1]


def leg(points, act=(), choices=(), limit=900.0, **more):
    made = {k: more.pop(k) for k in ("destinations",) if k in more}
    return {**outil.leg(points, act, choices, place=PLACE, limit=limit, **more), **made}


OLD = {n: json.load(open(os.path.join(ROOT, f"data/bot/{n}.json"), encoding="utf-8")) for n in ("chapitre11", "chapitre12")}

if __name__ == "__main__":
    EAST = via(via(walk("est"), 87, 95), 69, 65)
    WEST = via(walk("ouest"), -86, -82)
    write("data/bot/chapitre11_region.json", {
        "_doc": "Écrit par tools/region/bots_gue.py : le chapitre 11 dans la région, les deux rives, le duel, la clé, Kouassi et la nuit.",
        "expect_flags": OLD["chapitre11"]["expect_flags"] + ["region.gue.rallume"], "timeout_s": 2400.0, "etapes": [
            leg([stop(120, 135, 2)] + upto(EAST, 87, 95) + walk("sel") + walk("sel", True) + upto(after(EAST, 84, 88), 51, 41) + [[45.4, 30]]),
            leg([stop(-118.4, -135, 2)] + upto(WEST, -84, -76) + walk("abri") + walk("abri", True) + upto(after(WEST, -80, -70), -46, -16) + [[-42, -6], [-37, 6]]),
            leg([]), leg([]), leg([]), leg([stop(40, 22, 2)], travel=False)]})
    steps = [dict(s) for s in OLD["chapitre12"]["etapes"]]
    steps[0] = leg([[44, 20], stop(41, 23)], ["vers_camp"])
    steps[1] = leg([stop(92, -73, 2), [92, -84], stop(92, -98.6)], ["table_carte"], destinations=steps[1]["destinations"])
    steps[-1] = leg([stop(92, -74, 2), stop(92, -83, 4)], travel=False)
    # Le raccord régional ouvre aussi la Capitale ; conserver les quêtes de la route complète.
    steps[9] = {**outil.leg([stop(-99.4, 83, 3), [-104, 82], stop(-110.6, 82, 3), [-104, 83], stop(-100.4, 84.6, 3)], ["awa", "carte"], place=capitale.PLACE), "destinations": steps[9]["destinations"]}
    steps[10] = outil.moved(steps[10], capitale.T[0], capitale.T[1], capitale.PLACE)
    steps[13] = outil.moved(steps[13], capitale.J[0], capitale.J[1], capitale.PLACE)
    write("data/bot/chapitre12_region.json", {"_doc": "Écrit par tools/region/bots_gue.py : le chapitre 12 entier, camp et Capitale dans les régions récentes.", "expect_flags": OLD["chapitre12"]["expect_flags"], "timeout_s": 2400.0, "etapes": steps})
