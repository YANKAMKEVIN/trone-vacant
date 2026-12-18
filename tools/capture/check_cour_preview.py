"""Une capture de matériaux doit annoncer le vrai niveau graphique et être rendue."""
import json
import struct
from pathlib import Path
from check_lance_originale import check_image

OUT = Path("build/captures/duel_vivant")


def check_manifest(data):
    assert data["rendu"], "Un banc headless ne prouve pas les matériaux"
    assert data["graphismes"] == "haut", "Niveau haut explicite requis pour la revue artistique"
    assert data["resolution"] == [1920, 1080]
    if "adulte" in data:
        assert data["adulte"] and "adulte" in data["modele"], "Le nouvel aperçu doit montrer le vrai Kamé adulte"
    assert [s["nom"] for s in data["images"]] == ["cour_menu", "cour_menu_suite"]
    assert data["images"][0]["temps_s"] < data["images"][1]["temps_s"]
    assert data["statistiques"]["triangles"] > 10000
    if "raccords" in data:
        assert [s["nom"] for s in data["raccords"]] == ["raccord_gauche", "raccord_droite"]
        assert data["decalage_controle_m"] == 2.0

    if "menus" in data:
        check_menus(data["menus"])


def check_menus(menus):
    """Géométrie seule : également contrôlable sans image ni fenêtre native."""
    names = ["cour_" + command + "_" + lang for lang in ["fr", "en"]
             for command in ["techniques", "objets"]]
    assert [s["nom"] for s in menus] == names
    for shot in menus:
        assert shot["langue"] in ["fr", "en"] and shot["alpha"] > .99
        assert shot["lignes"] > 0
        x, y, width, height = shot["cadre"]
        assert x >= 960 and y >= 0 and width > 128 and height > 128
        assert x + width <= 1921 and y + height <= 1081


if __name__ == "__main__":
    manifest = json.loads((OUT / "cour.json").read_text())
    check_manifest(manifest)
    for shot in manifest["images"] + manifest.get("raccords", []) + manifest.get("menus", []):
        path = OUT / (shot["nom"] + ".png")
        check_image(path)
        assert struct.unpack(">II", path.read_bytes()[16:24]) == (1920, 1080)
    print("Cour native : deux vues du jeu au niveau haut vérifiées")
