#!/usr/bin/env python3
"""Écrit data/deux_d/bot/chapitre12.json et chapitre13.json : points par trace_bot.py (R=20) pour les lieux
discrets (toits, jardins, couloir) ; ailleurs le bot va de lui-même au déclencheur le plus proche."""
import json, os, subprocess
os.environ["R"] = "20"
def tr(lieu, depart, *cibles):
    out = subprocess.check_output(["python3", "tools/art/trace_bot.py", f"data/deux_d/lieux/{lieu}.json", depart, *cibles])
    return json.loads(out)
def pos(lieu, x, y):
    d = json.load(open(f"data/deux_d/lieux/{lieu}.json")); o = d["plan"]["origine"]; e = d["plan"]["echelle"]
    return [round((x - o[0]) / e[0], 2), round((y - o[1]) / e[1], 2)]
def voile(lieu, depart, *cibles, coupe=False):
    p = pos(lieu, *[float(v) for v in depart.split(",")])
    return [{"position": p, "agir": "voile_exploration", "attendre": 1.0}] + (tr(lieu, depart, *cibles)[:-1] if coupe else tr(lieu, depart, *cibles))  # le dernier point, décalé de quelques px, ne se rejoint pas : le déclencheur suivant prend le relais
quetes = {}
for q in ("pierre", "orage", "fauve", "buffle"):
    quetes[q] = f"!ch12.{q}=faite"
ch12 = {
 "_doc": "Bot 2D : tout le chapitre 12 (rallier) depuis --depart=chapitre12_camp : la table de la carte (JourneyLayer2D), Aya, les quatre quêtes communes, Awa, les toits sous le Voile, Ngono, les geôles (Mariam), le fleuve, Bakary et la fin. Même ordre de destinations que data/bot/chapitre12.json. Points : tools/art/bot1213.py.",
 "depart": "chapitre12_camp", "position": pos("camp_aube", 1034, 1304), "but": "chapitre12.fini", "delai_s": 1500,
 "destinations": ["source", "cercle", "paratonnerres", "lisiere", "termitieres", "faubourgs", "capitale"],
 "attendus": ["recit.ch12_00_depart", "recit.ch12_01_camp", "voyage.carte", "ch12.aya=faite", "deblocage.liee.source_des_veilleuses",
    "unite.veilleuses", "combat.patrouille_faubourg", "ch12.awa=faite", "awa.rejoint", "deblocage.liee.lame_fantome", "lettres.ebongue",
    "combat.geoles", "deblocage.liee.brume_du_fleuve", "ch12.mariam=faite", "mariam.liberee", "bakary.change_de_camp", "chapitre12.fini",
    "ch12.pierre=faite", "ch12.orage=faite", "ch12.fauve=faite", "ch12.buffle=faite"],
 "lieux": {
  "camp_aube": {"eviter": ["conseil", "conseil_a", "conseil_b"]},
  "portes_veilleuses": {"eviter": ["ndeye_ch12"], "eviter_tant_que": {"carte": "!ch12.aya=faite"}},
  "cercle_rois": {"eviter": ["tidiane_ch12"], "eviter_tant_que": {"q_pierre_carte": quetes["pierre"]}},
  "crete_paratonnerres": {"eviter_tant_que": {"q_orage_carte": quetes["orage"]}},
  "lisiere_brulee": {"eviter_tant_que": {"q_fauve_carte": quetes["fauve"]}},
  "piste_termitieres": {"eviter_tant_que": {"q_buffle_carte": quetes["buffle"]}},
  "faubourg_teinturiers": {"course": True, "eviter": ["issa_ch12"], "eviter_tant_que": {"carte": "!ch12.awa=faite"}},
  "toits_ekondo": {"course": True, "points": voile("toits_ekondo", "1010,1360", "1024,890")},
 }}
json.dump(ch12, open("data/deux_d/bot/chapitre12.json", "w"), ensure_ascii=False, indent=1)
ch13 = {
 "_doc": "Bot 2D : tout le chapitre 13 (la chambre scellée) depuis --depart=chapitre13 : le camp, Mbanda (preuve), les jardins sous le Voile, le couloir sans lune (garde, porte), la chambre, la salle du trône (alarme, Akissi), le retour au camp (frères, Sékou). Même chemin que data/bot/chapitre13.json. Points : tools/art/bot1213.py.",
 "depart": "chapitre13", "position": pos("camp_aube", 1034, 1304), "but": "chapitre13.fini", "delai_s": 1200,
 "destinations": ["mbanda"],
 "attendus": ["preuve.sage_femme", "deblocage.liee.pas_d_avance", "ch13.jardins_passes", "ch13.couloir_passe", "combat.garde_couloir",
    "deblocage.liee.bouclier_d_orage", "deblocage.liee.bucher_jumeau", "objet.testament", "objet.lettre_essomba", "deblocage.souffle_du_roi",
    "deblocage.liee.garde_du_roi", "combat.garde_akissi", "deblocage.liee.tourbillon", "ch13.koffi=rejoint", "ch13.yao=ecart",
    "ch13.sekou=revenu", "chapitre13.fini", "ch13.etape=fin"],
 "lieux": {
  "camp_aube": {"eviter_tant_que": {"table_carte": "!ch13.etape"}},
  "mbanda": {"eviter": ["carte_ch12", "seconde_lacs", "peur_lacs", "coumba_ch12", "foyer"]},
  "jardins_fleuve": {"course": True, "points": voile("jardins_fleuve", "1205,620", "1205,1500", "1205,1690")[:-2] + tr("jardins_fleuve", "1205,1500", "1205,1690")[-1:]},
  "couloir_sans_lune": {"course": True, "points": voile("couloir_sans_lune", "571,1999", "571,1400", "571,1100", coupe=True)},
 }}
json.dump(ch13, open("data/deux_d/bot/chapitre13.json", "w"), ensure_ascii=False, indent=1)
print("ok")
