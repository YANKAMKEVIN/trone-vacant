"""Contrat de preuve du prototype, distinct de sa validation artistique."""
import json
from pathlib import Path
import subprocess
from check_lance_originale import check_image

OUT = Path("build/captures/serment_du_ciel")
PHASES = ["preparation", "approche", "resistance", "elevation", "couronne", "convergence",
          "plongeon", "impact", "reception", "retour", "garde"]
SHOTS = ["menu", "preparation", "approche", "resistance", "elevation", "couronne", "convergence",
         "plongeon", "impact", "recul", "reception", "retour", "garde"]


def check(data, folder=OUT):
    assert data["prototype"] and data["adulte"] and data["catalogue_inchange"]
    assert data["graphismes"] == "haut" and "adulte" in data["modele"]
    assert 8.5 <= data["attaque_s"] < 9.5 and 10 < data["duree_s"] < 13
    assert data["phases"] == PHASES
    assert data["contacts"] == data["resolutions"] == 1
    assert data["energie"] == 75
    assert data["derive_m"] < .0001 and data["camera_restauree"]
    assert [s["nom"] for s in data["images"]] == SHOTS
    assert len([e for e in data["evenements"] if e["type"] == "degats"]) == 1
    assert not any(e["type"] == "refus" for e in data["evenements"])
    for shot in data["images"]:
        if shot["nom"] == "resistance":
            tip, target = shot["pointe"], shot["cible"]
            assert sum((tip[i] - target[i] - (1 if i == 1 else 0)) ** 2 for i in range(3)) < .15 ** 2
        if shot["nom"] == "impact":
            assert abs(shot["pointe"][1] - shot["cible"][1]) < .06
        if shot["nom"] in ["couronne", "convergence"]:
            assert shot["couronne_visible"]
            assert shot["hero"][1] > 2.5
            assert shot["pointe"][1] - shot["hero"][1] > 2.4
        if shot["nom"] in ["couronne", "convergence", "impact"]:
            assert shot["cadre"]
            for x, y, behind in shot["cadre"]:
                assert .02 < x < .98 and .08 < y < .94 and not behind
    if data["rendu"]:
        for shot in SHOTS:
            check_image(folder / (shot + ".png"))
        probe = json.loads(subprocess.check_output([
            "ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json", str(folder / "serment.mp4")]))
        assert [s["codec_type"] for s in probe["streams"]] == ["video"]
        assert (probe["streams"][0]["width"], probe["streams"][0]["height"]) == (1280, 720)
        assert abs(float(probe["format"]["duration"]) - data["duree_s"]) < 1


if __name__ == "__main__":
    data = json.loads((OUT / "serment.json").read_text())
    check(data)
    print("Serment : preuve native muette conforme" if data["rendu"] else
          "Serment : contrôle headless conforme, image et film à relire")
