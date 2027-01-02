"""Réserve d'Ekok : trois jarres physiques, à l'endroit de l'indice existant.

Le générateur complet l'emploie ; ce module peut aussi actualiser les seuls props
sans recalculer le relief, les arbres et la texture du sol.
"""
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def props():
    return [{"id": f"jarre_eau_{i}", "model": "res://assets/decor/prologue/jarre.glb",
             "position": [x, 0, z], "yaw_deg": yaw, "height": height,
             "collider": "cylinder", "collider_scale": .8}
            for i, x, z, yaw, height in [(1, -21.2, .3, 20, .9),
                                        (2, -21.6, .7, 80, .8),
                                        (3, -21.0, 2.2, 140, .9)]]


def update(place):
    ids = {p["id"] for p in props()}
    place["props"] = [p for p in place.get("props", []) if p.get("id") not in ids] + props()
    # Les semis précèdent cette réserve : aucune feuille à travers la poterie ou son ouverture.
    for group in place.get("semis_region", []):
        if group["piece"] in ("fougere", "taro", "racine_terre", "champignons"):
            group["points"] = [p for p in group["points"] if not any(
                math.hypot(p[0] - jar["position"][0], p[1] - jar["position"][2]) < 1.65
                for jar in props())]
    return place


if __name__ == "__main__":
    path = ROOT / "data/lieux/foret_region.json"
    path.write_text(json.dumps(update(json.loads(path.read_text())), ensure_ascii=False, indent=1))
