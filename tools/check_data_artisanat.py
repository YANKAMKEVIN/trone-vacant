"""Contrôle des données de la récolte, du foyer et de la forge (`data/artisanat/`, `recolte` des
lieux) : chaque objet nommé existe dans le sac, chaque point de récolte a un id unique, une
matière et une position [x, z]. Appelé par tools/check_data.py."""
from __future__ import annotations

import os


def check_craft(errors: list[str], load, data_dir: str) -> None:
    items = load("partie/objets.json", errors)
    battle_items = load("battle/objets.json", errors)
    techniques = load("battle/techniques.json", errors)
    craft = load("artisanat/artisanat.json", errors)
    known = set(items) - {"_doc"}

    def need(where: str, counts: dict) -> None:
        for item, n in counts.items():
            if item not in known:
                errors.append(f"{where} : objet « {item} » absent de partie/objets.json")
            if not isinstance(n, int) or n <= 0:
                errors.append(f"{where} : quantité de « {item} » invalide")

    for rid, recipe in craft.get("recettes", {}).items():
        need(f"artisanat recette {rid} (donne)", recipe.get("donne", {}))
        need(f"artisanat recette {rid} (demande)", recipe.get("demande", {}))
        if not recipe.get("donne") or not recipe.get("demande"):
            errors.append(f"artisanat recette {rid} : « donne » et « demande » obligatoires")
    ranks = craft.get("forge", {}).get("rangs", [])
    if len(ranks) != 5:
        errors.append("artisanat forge : cinq rangs attendus (dossier des systèmes)")
    for i, rank in enumerate(ranks, 1):
        need(f"artisanat forge rang {i}", rank.get("demande", {}))
    for iid, item in battle_items.items():
        if isinstance(item, dict) and "technique" in item and item["technique"] not in techniques:
            errors.append(f"battle/objets.json : {iid} lance une technique inconnue")
    for name in sorted(os.listdir(os.path.join(data_dir, "lieux"))):
        if not name.endswith(".json"):
            continue
        seen = set()
        for point in load(f"lieux/{name}", errors).get("recolte", []):
            pid = point.get("id", "")
            if not pid or pid in seen:
                errors.append(f"lieux/{name} : point de récolte sans id ou en double « {pid} »")
            seen.add(pid)
            if items.get(point.get("objet"), {}).get("sorte") != "materiaux":
                errors.append(f"lieux/{name} : récolte « {pid} » : « {point.get('objet')} » n'est pas une matière")
            if len(point.get("position", [])) != 2:
                errors.append(f"lieux/{name} : récolte « {pid} » sans position [x, z]")
