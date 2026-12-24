#!/usr/bin/env python3
"""Deux bots jouent le chapitre 5 dans la région (data/bot/chapitre5_region*.json), dans les deux ordres.

    python3 tools/region/bots_savanes.py

chapitre5_region : l'est d'abord (piste, camp), puis les falaises, la justice, la grande porte.
chapitre5_region_vent : les falaises d'abord, puis l'est, le pardon, les caves. À lancer avec --depart=chapitre5_region."""
import json
import os

from forme import curve
from savanes import ROOT, ROUTES


def walk(name, back=False, start=0, end=None):
    points = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(ROUTES[name][1])[::14]]
    return points[start:end][::-1 if back else 1]


def stop(x, z, wait=1.5):
    return {"position": [x, z], "attendre": wait}


def leg(points, act=(), choices=(), travel=True, place="savanes_region", limit=600.0):
    if travel and points and isinstance(points[-1], dict):  # le dernier point n'attend pas : le voyage clôt l'étape
        points = points[:-1] + [points[-1]["position"]]
    return {"place": place, "waypoints": points, "agir": list(act), "choix": list(choices), "attendre_voyage": travel,
            "run": True, "arrive_radius": 0.5, "timeout_s": limit, "stuck_s": 6.0}


def moved(step, dx, dz, place):
    """Replacer un ancien lieu ; une étape déjà régionale garde ses coordonnées."""
    if step.get("place") == place:
        return dict(step)
    move = lambda p: {**p, "position": [round(p["position"][0] + dx, 1), round(p["position"][1] + dz, 1)]} if isinstance(p, dict) else [round(p[0] + dx, 1), round(p[1] + dz, 1)]
    return {**step, "place": place, "waypoints": [move(p) for p in step["waypoints"]]}


TO_EAST = [[8, 8], [14, 3], [24, -4], [38, 0]]
FROM_EAST = [[38, 0], [24, -4], [12, 2]]
TO_WEST = [[0, 9], [-8, -3], [-24, -4], [-38, 0]]
FROM_WEST = [[-38, 0], [-24, -4], [-8, -2]]
EAST = walk("est", end=8) + [[97, 5], [102, 8], stop(103.6, 9.6), [100, 6], stop(103.6, 9.6)] + [[106, 4], [114, -6], [117, -13], stop(116.8, -15.4), [117, -23], [119.7, -24.6], [112, -40], [106, -45], stop(103, -48, 6)]
EAST_BACK = walk("est", True, start=0)
WEST = walk("falaises", end=12) + [[-94, 21], [-97, 12], [-97, 4], stop(-94.2, -3.6), [-97, 4], stop(-101, 5.8), [-97, 1.3], [-97.6, 0], [-98, -7]] + walk("falaises", start=16) + [stop(-130.8, -12, 6)]
WEST_BACK = walk("falaises", True)
COL = walk("col")
STEP = min(range(len(COL)), key=lambda i: abs(COL[i][0] - 27) + abs(COL[i][1] - 83)) + 1
START = COL[:STEP] + [[29.7, 82.4]] + COL[STEP:] + [[0, 46], stop(0, 44, 2), [0, 34], [1, 20], [3, 12], [5.0, 0], [5.4, -8], stop(9.9, -7.0), [5.4, -8], [5.0, 0], [2, 9], stop(-3.4, 9.8)]
NIGHT = [[4, 7], [5.0, 0], [4, -12], [0, -24], [0, -36]] + walk("grenier")
END = [leg([[3.0, 8.0], [5.5, 3.0], [1.0, -2.0], [0.0, -6.6], [0.0, -10.6]], ["escalier"], place="grand_grenier", limit=240.0)]
CAVES_END = [leg([[-6.0, 8.0], [-6.0, 1.0], [-3.0, -2.0], [0.0, -6.6], [0.0, -10.6]], ["escalier"], place="grand_grenier", limit=240.0)]
FLAGS = ["chapitre5.fini", "ch5.etape=fin", "nafi.compagne", "quete.tour=finie", "deblocage.vent", "secret.savanes_inscription", "secret.savanes_lance",
         "combat.hyenes_col", "combat.hyenes_piste", "combat.tour_de_guet", "combat.camp", "combat.champ_lance", "combat.falaises", "combat.tour", "combat.massamba",
         "province.hautes_savanes", "region.savanes.rallume"]


def write(name, doc, legs, flags):
    json.dump({"_doc": "Écrit par tools/region/bots_savanes.py : " + doc, "etapes": legs, "timeout_s": 2400.0, "expect_flags": FLAGS + flags},
              open(os.path.join(ROOT, f"data/bot/{name}.json"), "w", encoding="utf-8"), ensure_ascii=False)


if __name__ == "__main__":
    east, west = ["nafi", "traces"], ["lance_brisee", "inscription"]
    write("chapitre5_region", "l'est d'abord, la justice, la grande porte.", [
        leg(START, ["assiatou", "koffi"]), leg([stop(8.4, 4.6, 2)], ["tiemoko"]),
        leg(TO_EAST + EAST + EAST_BACK + FROM_EAST + TO_WEST + WEST + WEST_BACK + FROM_WEST + [stop(2, 7.5, 4)], east + west, [0, 0, 0], limit=1500.0),
        leg(NIGHT + [stop(2.7, -92.6, 4), [0, -97], stop(0, -100.2)], ["grande_porte"]), *END,
        leg([], choices=[0], place="toit_tour", limit=240.0), leg([], travel=False)], ["ch5.choix=justice", "combat.abords"])
    write("chapitre5_region_vent", "les falaises d'abord, le pardon, les caves.", [
        leg(START, ["assiatou", "koffi"]), leg([stop(8.4, 4.6, 2)], ["tiemoko"]),
        leg(TO_WEST + WEST + WEST_BACK + FROM_WEST + TO_EAST + EAST + EAST_BACK + FROM_EAST + [stop(2, 7.5, 4)], west + east, [0, 1, 0], limit=1500.0),
        leg([[-8, -3], [-24, -4], [-38, 0], [-46, -0.5], [-48, -14]] + walk("caves", start=3) + [[-31.4, -108.5], stop(-31.4, -111)], ["caves"]), *CAVES_END,
        leg([], choices=[0], place="toit_tour", limit=240.0), leg([], travel=False)], ["ch5.choix=pardon"])


    # Variante continue : la pierre a été demandée, trouvée puis rendue avant le conseil.
    crystal_at = min(range(len(WEST)), key=lambda i: sum((float(a) - b) ** 2 for a, b in zip(
        WEST[i].get("position", []) if isinstance(WEST[i], dict) else WEST[i], [-118.6, -37.8])))
    west_well = WEST[:crystal_at] + [[-118.6, -36], stop(-118.6, -37.8, 2)] + WEST[crystal_at:]
    write("chapitre5_region_puits", "quête du puits depuis le col, falaises d'abord, pardon, caves. --depart=chapitre5_region.", [
        leg(START, ["assiatou", "koffi"]), leg([stop(8.4, 4.6, 2)], ["tiemoko"]),
        leg([[0, 12], [-7, 12], [-7, 10.5], stop(-7, 8.8, 2)] + TO_WEST + west_well + WEST_BACK + FROM_WEST
            + [[-5.5, 10.5], [-7, 10.5], stop(-7, 8.8, 2)] + TO_EAST + EAST + EAST_BACK + FROM_EAST + [stop(2, 7.5, 4)],
            ["puits"] + west + ["cristal", "puits_retour"] + east, [0, 1, 0], limit=1500.0),
        leg([[-8, -3], [-24, -4], [-38, 0], [-46, -0.5], [-48, -14]] + walk("caves", start=3)
            + [[-31.4, -108.5], stop(-31.4, -111)], ["caves"]), *CAVES_END,
        leg([], choices=[0], place="toit_tour", limit=240.0), leg([], travel=False)],
        ["ch5.choix=pardon", "quete.puits=finie", "acte.hautes_savanes.puits_muet",
         "recit.ch5_q_puits_1", "recit.ch5_q_cristal", "recit.ch5_q_puits_2"])

    with open(os.path.join(ROOT, "data/debug_start/chapitre5_region.json"), encoding="utf-8") as source:
        well_start = json.load(source)
    well_start["_doc"] = "Départ normal du chapitre 5 continu ; variante de bot jouant aussi la quête du puits."
    with open(os.path.join(ROOT, "data/debug_start/chapitre5_region_puits.json"), "w", encoding="utf-8") as target:
        json.dump(well_start, target, ensure_ascii=False, indent=2)
