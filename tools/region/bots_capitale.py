#!/usr/bin/env python3
"""Quatre bots jouent les chapitres 12 à 14 avec la capitale (et le camp) en région : python3 tools/region/bots_capitale.py"""
import json
import os

import bots_savanes as outil
import capitale
from atelier import ROOT, write
from bots_foret import stop
from bots_gue import leg as camp_leg

PLACE = capitale.PLACE
TX, TZ = capitale.T[:2]
JX, JZ = capitale.J[:2]


def leg(points, act=(), choices=(), limit=600.0, **more):
    extra = {k: more.pop(k) for k in ("destinations", "armee") if k in more}
    return {**outil.leg(points, act, choices, place=PLACE, limit=limit, **more), **extra}


def moved(step, dx, dz):
    """Une étape d'un petit lieu, déplacée d'un bloc dans la région."""
    move = lambda p: {**p, "position": [round(p["position"][0] + dx, 1), round(p["position"][1] + dz, 1)]} if isinstance(p, dict) else [round(p[0] + dx, 1), round(p[1] + dz, 1)]
    return {**step, "place": PLACE, "waypoints": [move(p) for p in step["waypoints"]]}


OLD = {n: json.load(open(os.path.join(ROOT, f"data/bot/{n}.json"), encoding="utf-8")) for n in ("chapitre12", "chapitre13", "chapitre14", "chapitre14_palais")}
DOC = "Écrit par tools/region/bots_capitale.py : "

if __name__ == "__main__":
    steps = json.load(open(os.path.join(ROOT, "data/bot/chapitre12_region.json"), encoding="utf-8"))["etapes"]
    steps[9] = leg([stop(-99.4, 83, 3), [-104, 82], stop(-110.6, 82, 3), [-104, 83], stop(-100.4, 84.6, 3)], ["awa", "carte"], destinations=steps[9]["destinations"])
    steps[10], steps[13] = moved(steps[10], TX, TZ), moved(steps[13], JX, JZ)
    write("data/bot/chapitre12_capitale.json", {"_doc": DOC + "le chapitre 12 entier, camp et capitale en régions.", "expect_flags": OLD["chapitre12"]["expect_flags"], "timeout_s": 2400.0, "etapes": steps})
    steps = [dict(e) for e in OLD["chapitre13"]["etapes"]]
    steps[0] = camp_leg([stop(92, -80, 2), [92, -90], stop(92, -98.6)], ["table_carte"], destinations=steps[0]["destinations"])
    steps[2] = moved(steps[2], JX, JZ)
    steps[6] = camp_leg([stop(92, -74, 8)], travel=False)
    write("data/bot/chapitre13_region.json", {"_doc": DOC + "le chapitre 13, camp et jardins du fleuve en régions.", "expect_flags": OLD["chapitre13"]["expect_flags"], "timeout_s": 1800.0, "etapes": steps})
    steps = [dict(e) for e in OLD["chapitre14"]["etapes"]]
    steps[0] = {**camp_leg([stop(92, -73, 2)], [], [0]), "armee": steps[0]["armee"]}
    for i, at in ((1, (0, 112)), (2, (-42, 53)), (3, (92, -12.4)), (4, (0, -66))):
        steps[i] = {**steps[i], "place": PLACE, "waypoints": [stop(*at, 3)]}
    write("data/bot/chapitre14_region.json", {"_doc": DOC + "le siège : conseil au camp, plaine, brèche, porte du fleuve, jonction dans la cour.", "expect_flags": OLD["chapitre14"]["expect_flags"], "timeout_s": 2400.0, "etapes": steps})
    steps = [dict(e) for e in OLD["chapitre14_palais"]["etapes"]]
    steps[0] = leg([stop(0, -67, 2), [-4, -78], [0, -88], stop(0, -91, 2)], ["palais_portes"])
    steps[3] = {**steps[3], "place": PLACE, "waypoints": [stop(0, -72, 2)]}
    write("data/bot/chapitre14_palais_region.json", {"_doc": DOC + "la cour, le palais, le duel et l'aube, la cour en région.", "expect_flags": OLD["chapitre14_palais"]["expect_flags"] + ["region.capitale.rallume"], "timeout_s": 2400.0, "etapes": steps})
