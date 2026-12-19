"""Contrat du pilote lourd : vraies actions, coût, tête de l'arme et appuis."""
import json
import subprocess
from check_lance_originale import check_image


def check_mass(data, folder):
    assert data["adulte"] and "adulte" in data["modele"] and data["graphismes"] == "haut"
    effects = bool(data.get("effets_masse", False))
    assert data["arme"] == "masse" and data["sans_particules"] == (not effects) and not data["complet"]
    assert not data["sans_effets"]  # le verdict réel et le reflet de réussite restent présents
    assert 8 < data["duree_s"] < 35
    if data.get("camera_masse_version", 1) >= 2:
        assert data["garde_adverse"] == "garde_adulte/attente"
    assert [a["technique"] for a in data["actions"]] == ["frapper_masse", "fracas", "coup_de_tambour"]
    expected = {"menu", "garde_debut", "garde_fin"}
    for action, energy, kind in zip(data["actions"], [100, 70, 40], ["choc_masse", "fracture_masse", "tambour_masse"]):
        if effects:
            assert len(action["fx_contacts"]) == 1 and len(action["fx_contacts"][0]) == 1
            actual = action["fx_contacts"][0][0]
            assert actual["type"] == kind and actual["distance_tete_m"] < .001
            assert actual["fragments"] <= 7 and actual["anneaux"] <= 2
        elif "fx_contacts" in action:
            assert action["fx_contacts"] == [[]]
        assert action["acteur"] == "kame" and action["energie"] == energy
        assert len(action["contacts_s"]) == 1 and action["derive_m"] < .0001
        assert len(action["distances_tete_m"]) == 1 and action["distances_tete_m"][0] < .25
        if data.get("camera_masse_version", 1) >= 2:
            assert len(action["distances_torse_reel_m"]) == 1 and action["distances_torse_reel_m"][0] < .25
        assert [r["resultat"] for r in action["offense"]] == ["parfait"]
        assert action["fin_s"] > action["debut_s"] and action["pv_avant"] > action["pv_apres"]
        assert sum(e["type"] == "action" for e in action["events"]) == 1
        assert sum(e["type"] == "degats" for e in action["events"]) == 1
        assert not any(e["type"] == "refus" for e in action["events"])
        assert "bond_approche" in action["trajets"] and "bond_retrait" in action["trajets"]
        expected.update(action["nom"] + "_" + phase for phase in ["approche", "contact", "recul", "retour"])
    assert len(data["images"]) == 15 and {shot["nom"] for shot in data["images"]} == expected
    for shot in data["images"]:
        if data.get("camera_masse_version", 1) >= 2 and shot["nom"].endswith("_contact"):
            a = shot["poses"]["kame"]["torse_ecran"]
            b = shot["poses"]["garde_essomba#1"]["torse_ecran"]
            assert abs(a[0]-b[0]) > .075 and not a[2] and not b[2]
        assert shot["poses"]["kame"].get("ecart_main_m", 1) < .012
        for pose in shot["poses"].values():
            for x, y, behind in pose["cadre_pieds"]:
                assert .02 < x < .98 and .03 < y < .94 and not behind
    if data["rendu"]:
        for name in expected:
            check_image(folder / (name + ".png"))
        probe = json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-show_streams",
            "-show_format", "-of", "json", str(folder / "duel.mp4")]))
        assert [s["codec_type"] for s in probe["streams"]] == ["video"]
        assert (probe["streams"][0]["width"], probe["streams"][0]["height"]) == (1280, 720)
        assert abs(float(probe["format"]["duration"]) - data["duree_s"]) < 1
