"""Contrat de preuve : trois actions complètes sur un corps, film réellement muet."""
import json
from pathlib import Path
import subprocess

OUT = Path("build/captures/duel_vivant")


def check(data, folder=OUT):
    assert data["meme_corps"] and data["corps_id"]
    assert data["vitesse"] == 1.0
    assert 30 <= data["duree_s"] <= 45
    assert data["excursion_buste_m"] > .005
    rows = data["actions"]
    assert [r["acteur"] for r in rows] == ["kame", "garde_essomba#1", "kame"]
    assert [r["technique"] for r in rows] == ["frapper_lance", "frapper_garde", "frapper_lance"]
    for row in rows:
        assert row["derive_racine_m"] < .0001
        assert row["fin_s"] > row["debut_s"]
        assert len(row["contacts_s"]) == 1
        assert 0 < row["contacts_s"][0] < row["fin_s"] - row["debut_s"]
    if data["rendu"]:
        assert len(data["images"]) == 12
        for shot in data["images"]:
            assert (folder / (shot["nom"] + ".png")).stat().st_size > 10000
        for row, name in zip(rows, ["estoc_1", "riposte", "estoc_2"]):
            assert [r["phase"] for r in row["trajet"]] == [
                "avance_1", "avance_2", "retrait_1", "retrait_2"]
            for phase in ["raccord", "avance_1", "avance_2", "retrait_1", "retrait_2"]:
                assert (folder / f"{name}_{phase}.png").stat().st_size > 10000
        probe = json.loads(subprocess.check_output([
            "ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json",
            str(folder / "duel.mp4")]))
        assert all(s["codec_type"] != "audio" for s in probe["streams"])
        assert abs(float(probe["format"]["duration"]) - data["duree_s"]) < 1


if __name__ == "__main__":
    check(json.loads((OUT / "duel.json").read_text()))
    print("Duel vivant : preuve complète vérifiée")
