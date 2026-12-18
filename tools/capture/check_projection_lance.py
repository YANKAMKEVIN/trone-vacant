"""Contrat du pilote : vrai coût/contact, racine stable, trajet visible, film sans audio."""
import json
import subprocess
from pathlib import Path
from check_lance_originale import check_image

OUT = Path("build/captures/projection_lance")


def check(data, folder=OUT):
    assert data["technique"] == "trait_du_pere"
    assert data["graphismes"] == "haut" and "adulte" in data["modele"]
    assert 2 < data["duree_s"] < 12
    assert data["derive_max_m"] < 0.0001 and data["energie"] == 65
    assert len(data["contacts_s"]) == 1
    assert sum(e["type"] == "action" for e in data["events"]) == 1
    assert not any(e["type"] == "refus" for e in data["events"])
    assert any(e["type"] == "degats" for e in data["events"])
    shots = {p["nom"]: p for p in data["images"]}
    assert len(shots) == len(data["images"]) == 6
    assert set(shots) == {"menu", "preparation", "projection", "impact", "recuperation", "garde_fin"}
    for name in ["menu", "garde_fin"]:
        assert shots[name]["alpha_menu"] > 0.99, "Le menu doit avoir fini son fondu"
        pose = shots[name]["posture"]
        assert pose["ecart_pieds_m"] < pose["taille_m"] * 0.45
        assert pose["bassin_y_m"] > pose["taille_m"] * 0.36
        assert pose["tete_y_m"] > pose["taille_m"] * 0.75
        assert pose["prise_main_m"] < 0.012
    projectile = shots["projection"]
    assert 0.3 < projectile["progression"] < 0.95
    assert len(projectile["points_ecran"]) == 2
    for x, y, behind in projectile["points_ecran"]:
        assert 0.03 < x < 0.97 and 0.03 < y < 0.92 and not behind
    if data["rendu"]:
        for name in shots:
            check_image(folder / (name + ".png"))
        probe = json.loads(subprocess.check_output([
            "ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json",
            str(folder / "projection.mp4")]))
        assert [s["codec_type"] for s in probe["streams"]] == ["video"]
        assert (probe["streams"][0]["width"], probe["streams"][0]["height"]) == (1280, 720)
        assert abs(float(probe["format"]["duration"]) - data["duree_s"]) < 1


if __name__ == "__main__":
    data = json.loads((OUT / "projection.json").read_text())
    check(data)
    print("Projection de lance : contrat conforme ; images à relire" if data["rendu"]
          else "Projection de lance : contrôle headless conforme, pas de preuve visuelle")
