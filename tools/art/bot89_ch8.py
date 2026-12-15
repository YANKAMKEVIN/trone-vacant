#!/usr/bin/env python3
"""Écrit data/deux_d/bot/chapitre8_bois.json (voie du Bois sacré) : points par trace_bot.py (R=20)."""
import json, os, subprocess
os.environ["R"] = "20"
def tr(lieu, depart, *cibles):
    out = subprocess.check_output(["python3", "tools/art/trace_bot.py", f"data/deux_d/lieux/{lieu}.json", depart, *cibles])
    return json.loads(out)
def pos(lieu, x, y):
    d = json.load(open(f"data/deux_d/lieux/{lieu}.json")); o = d["plan"]["origine"]; e = d["plan"]["echelle"]
    return [round((x - o[0]) / e[0], 2), round((y - o[1]) / e[1], 2)]
attendus = ["chapitre8.fini", "ch8.etape=fin", "province.foret_racines", "combat.singes", "combat.fourmis", "combat.yande",
    "combat.traqueurs", "combat.serpents", "combat.couleuvre", "combat.poste", "combat.bakary", "bakary_promesse", "yande.compagne",
    "ch8.choix=bois", "combat.torches_bas", "combat.archers_haut", "combat.zoa", "serment.foret_racines=refuse"]
r = {"_doc": "Bot 2D : tout le chapitre 8 (forêt des Racines), voie du Bois sacré, depuis --depart=chapitre8_bois : lisière, Ekok, couvert, camp rebelle, vieux fromager, ravin rouge, montée, bois sacré, lisière brûlée (Bakary), serment. Mêmes choix et mêmes combats que data/bot/chapitre8_bois.json en 3D ; les quêtes d'habitants sont laissées. Les points (mètres du récit) traversent les postes de combat : tools/art/bot89_ch8.py.",
 "depart": "chapitre8_bois", "position": pos("lisiere", 570, 1860), "but": "chapitre8.fini", "delai_s": 800, "attendus": attendus,
 "lieux": {
  "lisiere": {"points": tr("lisiere", "570,1860", "660,1190:1", "530,800:1", "430,314")},
  "ekok": {"eviter": ["foyer", "gue", "jarres", "femme_grenier", "enfant_nuit", "vers_lisiere"],
           "eviter_tant_que": {"vers_couvert": "ch8.pas>=5", "vers_ravin": "!ch8.pas>=9 | ch8.pas>=10"},
           "en_dernier": ["vers_couvert", "vers_ravin", "vers_montee"], "choix": [0]},
  "couvert": {"passages": [
                {"si": "ch8.pas>=5 & !ch8.pas>=6", "points": tr("couvert", "990,890", "1310,580:1", "2014,986")},
                {"si": "ch8.pas>=6 & !ch8.pas>=7", "points": tr("couvert", "2010,1104", "1310,580:1", "1270,1174")}],
              "eviter": ["nid"], "eviter_tant_que": {"vers_ekok": "!ch8.pas>=7", "vers_camp": "ch8.pas>=6", "vers_fromager": "!ch8.pas>=6 | ch8.pas>=7"},
              "en_dernier": ["vers_camp", "vers_fromager", "vers_ekok"]},
  "camp_rebelle": {"eviter": ["kassoum", "guerisseuse", "guet"], "eviter_tant_que": {"vers_couvert": "!recit.ch8_05_blesses"}, "en_dernier": ["vers_couvert"]},
  "vieux_fromager": {"points": tr("vieux_fromager", "1026,1170", "1024,808:1", "1024,1286"), "eviter": ["gardien", "autel"], "eviter_tant_que": {"vers_couvert": "!recit.ch8_06_lien"}, "en_dernier": ["vers_couvert"]},
  "ravin_rouge": {"points": tr("ravin_rouge", "1374,768", "940,820:1", "1462,694"), "eviter": ["barrage", "bord", "ecorces"], "eviter_tant_que": {"vers_ekok": "!ch8.pas>=10"}, "en_dernier": ["vers_ekok"]},
  "montee": {"points": tr("montee", "594,1776", "636,1199:1", "580,730:1", "194,386"), "eviter": ["vers_ekok", "vers_clairiere"], "en_dernier": ["vers_bois"]},
  "bois_sacre": {"points": tr("bois_sacre", "1008,1038", "1024,1040:1")},
  "lisiere_brulee": {"points": tr("lisiere_brulee", "1026,1104", "1024,768:1")}}}
json.dump(r, open("data/deux_d/bot/chapitre8_bois.json", "w"), ensure_ascii=False, indent=1)
print("ok")
