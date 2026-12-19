"""Preuve du duel adulte : la référence accepte les défauts visuels qu'elle doit mesurer."""
import json
import sys
from pathlib import Path
import subprocess
from check_lance_originale import check_image
OUT=Path("build/captures/duel_adulte")

def check(data,folder=OUT):
    if data.get("arme") == "masse":
        from check_duel_masse import check_mass
        return check_mass(data, folder)
    if data.get("arme") == "sabre":
        return check_sabre(data, folder)
    assert data["adulte"] and "adulte" in data["modele"] and data["graphismes"]=="haut"
    assert 5<data["duree_s"]<70
    names=[a["nom"] for a in data["actions"]]
    if data["complet"]:
        assert names==["frapper","riposte","percee","esquive","balayage","final"]
        dodge=data["actions"][3]
        assert len(dodge["defenses"])==1 and dodge["defenses"][0]["resultat"]=="esquive"
        assert dodge["pv_avant"]==dodge["pv_apres"] and data["issue"]=="victoire"
        frames=dodge["images_defense"]
        assert len(frames)>5
        for frame in frames:
            assert frame["plan"]=="tour"
            assert len(frame["pieds"])==2
            for x,y,behind in frame["pieds"]: assert .02<x<.98 and .08<y<.86 and not behind
    else: assert names==["frapper","riposte","percee","balayage"]
    if not data["complet"]: assert data["sans_effets"] and len(data["actions"])==4
    for a in data["actions"]:
        assert len(a["contacts_s"])==1 and a["derive_m"]<.0001
        assert a["fin_s"]>a["debut_s"]
        assert sum(e["type"]=="action" for e in a["events"])==1
        assert not any(e["type"]=="refus" for e in a["events"])
    expected={"menu","garde_debut","garde_fin"}
    if data["complet"]: expected.update(["esquive_annonce","esquive_defense"])
    for a in data["actions"]:
        expected.update(a["nom"]+"_"+p for p in ["approche","contact","recul","retour"])
    assert {s["nom"] for s in data["images"]}==expected
    assert len(data["images"])==len(expected)
    if data["complet"] and data.get("rendu",False):
        shot=next(s for s in data["images"] if s["nom"]=="esquive_defense")
        feet=shot["poses"]["kame"]["cadre_pieds"]
        assert len(feet)==2
        for x,y,behind in feet: assert .02<x<.98 and .08<y<.86 and not behind
        assert len(shot["cercles_defense"])==1
        assert sum((shot["cercles_defense"][0][i]-shot["cible_defense"][i])**2 for i in [0,1])<.001**2
        assert shot["ancrage_defense"]=="os_tete"
        assert sum((shot["cercles_defense"][0][i]-shot["tete_defense"][i])**2 for i in [0,1])<.05**2
    if data["rendu"]:
        for name in expected: check_image(folder/(name+".png"))
        probe=json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-show_format","-of","json",str(folder/"duel.mp4")]))
        assert [s["codec_type"] for s in probe["streams"]]==["video"]
        assert (probe["streams"][0]["width"],probe["streams"][0]["height"])==(1280,720)
        assert abs(float(probe["format"]["duration"])-data["duree_s"])<1

def check_sabre(data, folder=OUT):
    if "garde_adverse" in data:
        assert data["garde_adverse"] == "garde_adulte/attente"
    assert data["adulte"] and "adulte" in data["modele"] and data["graphismes"] == "haut"
    assert data.get("sans_particules", data["sans_effets"]) and not data["complet"] and 2 < data["duree_s"] < 20
    assert len(data["actions"]) == 1
    action = data["actions"][0]
    assert action["technique"] == "frapper_sabre" and action["acteur"] == "kame"
    assert len(action["contacts_s"]) == 2 and action["contacts_s"][1] > action["contacts_s"][0]
    assert len(action["distances_lame_m"]) == 2 and max(action["distances_lame_m"]) < .25
    assert [r["resultat"] for r in action["offense"]] == ["parfait", "parfait"]
    assert action["derive_m"] < .0001 and action["energie"] == 100
    assert sum(e["type"] == "action" for e in action["events"]) == 1
    assert sum(e["type"] == "degats" for e in action["events"]) == 2
    assert not any(e["type"] == "refus" for e in action["events"])
    assert "bond_approche" in action["trajets"]
    expected = {"menu", "garde_debut", "garde_fin", "sabre_approche", "sabre_retour"}
    expected.update("sabre_%d_%s" % (beat, phase) for beat in [0, 1] for phase in ["contact", "recul"])
    assert len(data["images"]) == 9 and {s["nom"] for s in data["images"]} == expected
    for shot in data["images"]:
        if data.get("camera_sabre_version", 1) >= 2 and shot["nom"].endswith("_contact"):
            a = shot["poses"]["kame"]["torse_ecran"]
            b = shot["poses"]["garde_essomba#1"]["torse_ecran"]
            assert abs(a[0]-b[0]) > .075 and not a[2] and not b[2]
        for pose in shot["poses"].values():
            for x, y, behind in pose["cadre_pieds"]:
                assert .02 < x < .98 and .03 < y < .94 and not behind
    if data["rendu"]:
        for name in expected: check_image(folder / (name + ".png"))
        probe = json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-show_streams",
            "-show_format", "-of", "json", str(folder / "duel.mp4")]))
        assert [s["codec_type"] for s in probe["streams"]] == ["video"]
        assert (probe["streams"][0]["width"], probe["streams"][0]["height"]) == (1280, 720)
        assert abs(float(probe["format"]["duration"]) - data["duree_s"]) < 1

if __name__=="__main__":
    folder=Path("build/captures/duel_sabre") if "--sabre" in sys.argv else OUT
    if "--masse" in sys.argv: folder=Path("build/captures/duel_masse")
    x=json.loads((folder/"duel.json").read_text());check(x, folder)
    print("Duel adulte : preuve native muette conforme" if x["rendu"] else "Duel adulte : contrôle headless conforme, image à relire")
