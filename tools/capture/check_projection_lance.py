"""Contrat du pilote : vrai coût/contact, racine stable, trajet visible, film sans audio."""
import json
import math
import sys
import subprocess
from pathlib import Path
from check_lance_originale import check_image

OUT = Path("build/captures/projection_lance")


def check(data, folder=OUT):
    assert data["technique"] in ["trait_du_pere", "cercle_de_lance", "garde_lointaine"]
    circle = data["technique"] == "cercle_de_lance"
    guard = data["technique"] == "garde_lointaine"
    assert data["graphismes"] == "haut" and "adulte" in data["modele"]
    assert 2 < data["duree_s"] < 12
    assert data["derive_max_m"] < 0.0001 and data["energie"] == (60 if circle or guard else 65)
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
    if circle or guard:
        targets = data["cibles"]
        assert len(targets) == len(set(targets)) == 4
        assert sum(e["type"] == "degats" for e in data["events"]) == 4
        rays = projectile["projectiles"]
        assert len(rays) == 4 and {r["cible"] for r in rays} == set(targets)
        for ray in rays:
            assert .3 < ray["progression"] < .95
            assert len(ray["points_ecran"]) == 2
            for x, y, behind in ray["points_ecran"]:
                assert .03 < x < .97 and .03 < y < .92 and not behind
        for uid in targets:
            lower, upper = (.22, .26) if guard else (.08, .14)
            assert lower < data["reactions_m"][uid] < upper
            assert data["retours_cibles_m"][uid] < .0001
    if guard:
        assert projectile["fronts"] == 1
        if projectile.get("front_version", 1) >= 2:
            zone = projectile["zone_front"]
            assert 0 < zone["rayon_min_m"] < zone["rayon_max_m"]
            assert zone["angle_min_rad"] < zone["angle_max_rad"]
            for ray in projectile["projectiles"]:
                assert ray["couvert"]
                delta = [b-a for a,b in zip(ray["source_m"],ray["cible_m"])]
                radius = math.hypot(delta[0],delta[2])
                angle = math.atan2(sum(a*b for a,b in zip(delta,zone["cote"])),
                                   sum(a*b for a,b in zip(delta,zone["avant"])))
                assert zone["rayon_min_m"] <= radius <= zone["rayon_max_m"]
                assert zone["angle_min_rad"] <= angle <= zone["angle_max_rad"]
                assert abs(ray["cible_m"][1]-zone["centre_y_m"]) <= zone["hauteur_m"]*.5
        assert sum(e["type"] == "recul" for e in data["events"]) == 4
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
    folder = Path("build/captures/cercle_lance") if "--cercle" in sys.argv else OUT
    if "--garde" in sys.argv: folder = Path("build/captures/garde_lointaine")
    data = json.loads((folder / "projection.json").read_text())
    check(data, folder)
    print("Projection de lance : contrat conforme ; images à relire" if data["rendu"]
          else "Projection de lance : contrôle headless conforme, pas de preuve visuelle")
