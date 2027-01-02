#!/usr/bin/env python3
"""Écrit data/deux_d/bot/chapitre9.json (voie Briser la chaîne) : points par trace_bot.py (R=20)."""
import json, os, subprocess
os.environ["R"] = "20"
def tr(lieu, depart, *cibles):
    out = subprocess.check_output(["python3", "tools/art/trace_bot.py", f"data/deux_d/lieux/{lieu}.json", depart, *cibles])
    return json.loads(out)
def pos(lieu, x, y):
    d = json.load(open(f"data/deux_d/lieux/{lieu}.json")); o = d["plan"]["origine"]; e = d["plan"]["echelle"]
    return [round((x - o[0]) / e[0], 2), round((y - o[1]) / e[1], 2)]
attendus = ["chapitre9.fini", "ch9.etape=fin", "premiere_trahison", "modou_vivant", "ch9.pa_eboa_mort", "deblocage.eau", "province.grand_fleuve",
    "combat.crocos_berge", "combat.moustiques", "combat.mangrove_1", "combat.mangrove_2", "combat.iles_berge", "combat.grand_crocodile",
    "combat.hippos", "combat.silure_fleuve", "combat.gue_epreuve", "combat.embuscade", "fleuve.choix=briser_chaine", "fleuve.vannes=reprises",
    "combat.vannes_1", "combat.vannes_2", "combat.vannes", "combat.ponton_1", "combat.ponton_2", "combat.modou_tour", "serment.grand_fleuve=jure"]
r = {"_doc": "Bot 2D : tout le chapitre 9 (Grand Fleuve), voie Briser la chaîne, depuis --depart=chapitre9_briser : piste du limon, Itôndo (festin, Akwa, Sahko, passeur), mangrove, îles basses, gué, veillée, embuscade, salines, vannes, péage (pontons), tour de la chaîne, serment. Mêmes choix que data/bot/chapitre9.json en 3D. Les points (mètres du récit) traversent les postes de combat : tools/art/bot89_ch9.py.",
 "depart": "chapitre9_briser", "position": pos("piste_limon", 571, 1630), "but": "chapitre9.fini", "delai_s": 1400, "attendus": attendus,
 "lieux": {
  "piste_limon": {"points": tr("piste_limon", "571,1630", "777,1483:1", "356,1040:1", "580,251")},
  "itondo": {"eviter": ["foyer"], "choix": [0],
             "eviter_tant_que": {"passeur": "!recit.ch9_q_sahko | !recit.ch9_q_akwa", "dormir": "!indice.grand_fleuve.lanterne", "etonde": "!ch9.ekwalla_parle"}},
  "mangrove": {"points": tr("mangrove", "570,1782", "350,1420:1", "358,650:1"), "en_dernier": ["vers_iles"]},
  "iles_basses": {"points": tr("iles_basses", "570,1686", "752,1418:1", "648,581:1"), "en_dernier": ["vers_gue"]},
  "gue_hippopotames": {"points": tr("gue_hippopotames", "570,1716", "490,1370:1", "571,926:1"), "en_dernier": ["vers_itondo"]},
  "salines": {"choix": [0], "eviter": ["trouvaille_sechoir"], "eviter_tant_que": {"depart": "!recit.ch9_q_ndjock | !fleuve.vannes=reprises"}, "en_dernier": ["depart"]},
  "vannes": {"points": tr("vannes", "474,1722", "550,1490:1", "459,1067:1", "580,440:1")},
  "peage_pointe": {"points": tr("peage_pointe", "570,1728", "410,1390:1", "460,1090:1", "571,413")},
  "tour_chaine": {"points": tr("tour_chaine", "1026,954", "1024,741:1")}}}
json.dump(r, open("data/deux_d/bot/chapitre9.json", "w"), ensure_ascii=False, indent=1)
print("ok")
