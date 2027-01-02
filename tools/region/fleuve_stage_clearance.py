"""Garder la petite berge de Pa Eboa libre, sans réensemencer le reste du fleuve."""

RIVE = {"centre": [-94, 49], "taille": [3.4, 4.6]}


def _tree_on_bank(x, z):
    return (x + 94) ** 2 + (z - 49) ** 2 < 9


def _funeral_lane(piece, x, z):
    # Coque fleurie, puis deux pirogues des îles : ne pas faire traverser les tiges.
    departure = piece in ("papyrus", "roseliere") and 38.5 < x < 44 and -40.5 < z < -26.5
    returning = piece in ("papyrus", "roseliere", "nenuphars") and 44 < x < 55 and -53 < z < -40
    return departure or returning


def apply(layout):
    """Même retrait pour le vrai arbre et son collider, puis masque local d'herbes."""
    for sow in layout.get("semis_region", []):
        sow["points"] = [p for p in sow["points"] if not _funeral_lane(sow["piece"], p[0], p[1])]
        if sow["piece"] not in ("paletuvier", "paletuvier_b"):
            continue
        sow["points"] = [p for p in sow["points"] if not _tree_on_bank(p[0], p[1])]
    layout["blocs"] = [
        block for block in layout.get("blocs", [])
        if not (block["id"].startswith("paletuvier_") and
                _tree_on_bank(block["position"][0], block["position"][2]))
    ]
    areas = layout.setdefault("herbes", {}).setdefault("vides", [])
    if RIVE not in areas:
        areas.append({"centre": RIVE["centre"].copy(), "taille": RIVE["taille"].copy()})
    return layout
