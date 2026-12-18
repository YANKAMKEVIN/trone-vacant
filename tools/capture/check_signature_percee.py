"""Preuve native de la préparation jusqu'au retour en garde, sur les deux âges."""
import json
from pathlib import Path
import subprocess
from check_lance_originale import check_image

OUT = Path("build/captures/signature_percee")


def check(data, folder=OUT):
    assert data["graphismes"] == "haut"
    assert 10 < data["duree_s"] < 50
    rows = data["actions"]
    assert [r["nom"] for r in rows] == ["ordinaire", "foudre_enfant", "foudre_adulte", "foudre_adulte_x2"]
    assert rows[0]["corps_id"] == rows[1]["corps_id"]
    assert rows[2]["corps_id"] == rows[3]["corps_id"]
    assert rows[2]["corps_id"] != rows[1]["corps_id"]
    assert [r["adulte"] for r in rows] == [False, False, True, True]
    expected = {r["nom"] + "_" + phase for i, r in enumerate(rows) for phase in
                (["menu", "contact", "recul", "garde"] +
                 (["preparation", "execution", "recuperation"] if i else []))}
    assert {s["nom"] for s in data["images"]} == expected
    assert len(data["images"]) == len(expected)
    for i, row in enumerate(rows):
        assert row["derive_m"] < .0001 and row["nettoye"]
        assert len(row["contacts_s"]) == 1
        assert "refus" not in row["consequences"] and "degats" in row["consequences"]
        assert sum(d["montant"] for d in row["degats"]) > 0
        if i:
            assert row["energie"] == 75
            assert row["phases"] == ["preparation", "execution", "contact", "recuperation", "garde"]
            assert [m["phase"] for m in row["moments"]] == ["preparation", "execution", "recuperation"]
    if data["rendu"]:
        for shot in data["images"]:
            check_image(folder / (shot["nom"] + ".png"))
        probe = json.loads(subprocess.check_output([
            "ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json", str(folder / "signature.mp4")]))
        assert [s["codec_type"] for s in probe["streams"]] == ["video"]
        assert (probe["streams"][0]["width"], probe["streams"][0]["height"]) == (1280, 720)
        assert abs(float(probe["format"]["duration"]) - data["duree_s"]) < 1


if __name__ == "__main__":
    data = json.loads((OUT / "signature.json").read_text())
    check(data)
    print("Percée/Foudre : preuve native muette conforme" if data["rendu"] else
          "Percée/Foudre : contrôle headless conforme, image et film non validés")
