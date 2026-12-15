#!/usr/bin/env python3
"""Écrit data/deux_d/bot/chapitre10.json et chapitre11.json : points par trace_bot.py (R=20) ; mêmes choix que data/bot/chapitre1{0,1}.json en 3D."""
import json, os, subprocess, sys
os.environ["R"] = "20"
def tr(lieu, depart, *cibles):
    out = subprocess.check_output(["python3", "tools/art/trace_bot.py", f"data/deux_d/lieux/{lieu}.json", depart, *cibles])
    return json.loads(out)
def pos(lieu, x, y):
    d = json.load(open(f"data/deux_d/lieux/{lieu}.json")); o = d["plan"]["origine"]; e = d["plan"]["echelle"]
    return [round((x - o[0]) / e[0], 2), round((y - o[1]) / e[1], 2)]
def passage(lieu, *cibles, depart=None):
    d = json.load(open(f"data/deux_d/lieux/{lieu}.json"))
    x, y = depart or d["depart"]["position"]
    return {"points": tr(lieu, f"{x},{y}", *[f"{c[0]},{c[1]}:1" for c in cibles])}
def poste(lieu, *noms):
    d = json.load(open(f"data/deux_d/lieux/{lieu}.json"))
    return [d["postes"][n] for n in noms]
def ecrire(n, depart, lieu0, xy0, delai, doc, lieux):
    flags = json.load(open(f"data/bot/chapitre{n}.json"))["expect_flags"]
    r = {"_doc": doc, "depart": depart, "position": pos(lieu0, *xy0), "but": f"chapitre{n}.fini", "delai_s": delai, "attendus": flags, "lieux": lieux}
    json.dump(r, open(f"data/deux_d/bot/chapitre{n}.json", "w"), ensure_ascii=False, indent=1)
    print("ok", n)
LIEUX10 = {
    "mbehla": {"eviter_tant_que": {"depart": "!seconde_trahison_dejouee"}, "choix": [0, 0]},
    "vallee": {"eviter_tant_que": {"depart": "!recit.ch10_q_chant_1 | !recit.ch10_q_veuves"}, "choix": [1]},
    "sentier_falaises": passage("sentier_falaises", *poste("sentier_falaises", "corniche_1", "corniche_2")),
    "bergeries": {**passage("bergeries", *poste("bergeries", "enclos_est", "enclos_ouest")), "eviter_tant_que": {"vers_falaises": "!recit.ch10_q_chant_2"}},
    "falaises_aigles": passage("falaises_aigles", *poste("falaises_aigles", "corniche", "grotte")),
    "pierre_serment": {**passage("pierre_serment", *poste("pierre_serment", "aigle_epreuve")), "eviter_tant_que": {"vers_mbehla": "!recit.ch10_06_secret | !recit.ch10_q_feu_1 | !recit.ch10_q_chant_3"}},
    "cretes_feux": {**passage("cretes_feux", *poste("cretes_feux", "tour_1", "tour_2")), "eviter_tant_que": {"vers_fort": "!recit.ch10_q_feu_2"}},
    "fort_col": {**passage("fort_col", *poste("fort_col", "cour", "falaise_1", "falaise_2")), "eviter_tant_que": {"tour_porte": "!recit.ch10_q_feu_3", "tour_falaise": "!recit.ch10_q_feu_3"}},
    "tour_feu_signal": passage("tour_feu_signal", *poste("tour_feu_signal", "ngambi")),
}
LIEUX11 = {
    "rive_est": passage("rive_est", *poste("rive_est", "eclaireurs_est", "grenier_chacals", "chacals_est")),
    "rive_ouest": passage("rive_ouest", *poste("rive_ouest", "eclaireurs_ouest", "abri_chacals")),
}
which = sys.argv[1:] or ["10", "11"]
if "10" in which:
    ecrire(10, "chapitre10_hospitalite", "sentier_falaises", (602, 1817), 1700,
           "Bot 2D : tout le chapitre 10 (Hautes Terres), voie Hospitalité, depuis --depart=chapitre10_hospitalite. Mêmes choix que data/bot/chapitre10.json en 3D. Points : tools/art/bot1011.py.", LIEUX10)
if "11" in which:
    ecrire(11, "chapitre11", "rive_est", (578, 1817), 1200,
           "Bot 2D : tout le chapitre 11 (le gué) depuis --depart=chapitre11. Mêmes choix que data/bot/chapitre11.json en 3D. Points : tools/art/bot1011.py.", LIEUX11)
