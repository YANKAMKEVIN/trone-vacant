"""Contrat de preuve : trois actions complètes sur un corps, film réellement muet."""
import json
from pathlib import Path
import subprocess

from check_lance_originale import check_image

OUT = Path("build/captures/duel_vivant")


def check_video(probe, duration):
    assert [s["codec_type"] for s in probe["streams"]] == ["video"]
    video = probe["streams"][0]
    assert (video["width"], video["height"]) == (1280, 720), "film et PNG doivent partager le même cadre"
    assert abs(float(probe["format"]["duration"]) - duration) < 1


def check(data, folder=OUT):
    assert data["meme_corps"] and data["corps_id"]
    assert data["vitesse"] == 1.0
    assert data["issue"] == "victoire"
    assert data["visibilite"]["images_evaluees"] >= data["duree_s"] * 29
    assert data["visibilite"]["images_masquees"] == 0
    assert len(data["reactions"]) == 3
    assert all(r["angle_rad"] > .005 or r["chute"] for r in data["reactions"])
    assert 20 <= data["duree_s"] <= 45
    assert data["graphismes"] == "haut"
    assert data["excursion_buste_m"] > .005
    rows = data["actions"]
    assert [r["acteur"] for r in rows] == ["kame", "garde_essomba#1", "kame"]
    assert [r["technique"] for r in rows] == ["frapper_lance", "frapper_garde", "frapper_lance"]
    for row in rows:
        assert row["derive_racine_m"] < .0001
        assert "refus" not in row["consequences"]
        assert "degats" in row["consequences"]
        assert sum(event["montant"] for event in row["degats"]) > 0
        assert row["fin_s"] > row["debut_s"]
        assert len(row["contacts_s"]) == 1
        assert 0 < row["contacts_s"][0] < row["fin_s"] - row["debut_s"]
    if data["rendu"]:
        assert len(data["images"]) == 15
        for shot in data["images"]:
            check_image(folder / (shot["nom"] + ".png"))
        for row, name in zip(rows, ["estoc_1", "riposte", "estoc_2"]):
            assert [r["phase"] for r in row["trajet"]] == [
                "avance_1", "avance_2", "retrait_1", "retrait_2"]
            for phase in ["raccord", "avance_1", "avance_2", "retrait_1", "retrait_2"]:
                check_image(folder / f"{name}_{phase}.png")
        probe = json.loads(subprocess.check_output([
            "ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json",
            str(folder / "duel.mp4")]))
        check_video(probe, data["duree_s"])


if __name__ == "__main__":
    check(json.loads((OUT / "duel.json").read_text()))
    print("Duel vivant : preuve complète vérifiée")
