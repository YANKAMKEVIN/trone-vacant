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
    assert [s["nom"] for s in data["images"]] == ["cour_menu", "cour_menu_suite"]
    assert data["images"][0]["temps_s"] < data["images"][1]["temps_s"]
    assert data["statistiques"]["triangles"] > 10000
    if "raccords" in data:
        assert [s["nom"] for s in data["raccords"]] == ["raccord_gauche", "raccord_droite"]
        assert data["decalage_controle_m"] == 2.0


if __name__ == "__main__":
    manifest = json.loads((OUT / "cour.json").read_text())
    check_manifest(manifest)
    for shot in manifest["images"] + manifest.get("raccords", []):
        path = OUT / (shot["nom"] + ".png")
        check_image(path)
        assert struct.unpack(">II", path.read_bytes()[16:24]) == (1920, 1080)
    print("Cour native : deux vues du jeu au niveau haut vérifiées")
