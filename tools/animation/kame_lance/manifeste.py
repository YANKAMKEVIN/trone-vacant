"""Manifeste de livraison : relit gestes.json, la cuisson (Blender) et le contrôle Godot.

python3 manifeste.py <build/kame_lance> <sortie.json>
"""
import json
import sys
from pathlib import Path

ICI = Path(__file__).resolve().parent
ECARTS_COMMUNS = [
    "Prises : chaque geste nomme la sienne (champ « prise » de chaque action) ; l'attache à "
    "donner au jeu pour chacune est dans lance.prises (rotation_deg en ordre YXZ, position en "
    "mètres dans le repère de l'os RightHand, échelle 1,35 / 1,70 appliquée par le jeu). "
    "« poing » (estoc) : manche dans le canal du poing fermé, main droite à 0,38 m derrière "
    "l'origine de la maille (près du talon). « creux » (percée, balayage) : première version.",
    "Pagne : poids des panneaux du pagne repeints (bassin en haut, part des deux cuisses "
    "jusqu'à 62 % à l'ourlet) dans ce GLB ; kame.glb (modèle utilisé par le jeu) n'est pas "
    "modifié : voir tools/animation/kame_lance/jupe.py pour reporter la correction.",
    "Longueur : manche 1,85 × 1,35 / 1,70 = 1,469 m comme demandé ; le jeu ajoute le fer "
    "(0,32 × 0,794 = 0,254 m) au-delà : 1,723 m de la garde du talon à la pointe.",
    "Le GLB livré ne contient pas les animations de locomotion (repos, marche, course) : "
    "elles restent seulement dans kame.glb, inchangées.",
    "Squelette : mêmes 34 os, mêmes parents, poses de repos identiques à 1e-4 près ; la "
    "peau liste ses articulations dans un autre ordre (sans effet sur les pistes, liées par nom).",
    "Godot écarte à l'import les pistes de rotation constantes égales au repos (32 ou 33 pistes "
    "de rotation selon le geste, plus la position du bassin).",
]
ECARTS = {
    "kame_lance_estoc": ["Clés générées par tools/animation/kame_estoc/estoc.py depuis "
                         "estoc.json (cinq phases, décalage bassin → buste → lance).",
                         "La main gauche glisse le long du manche pendant la poussée (de 0,32 m "
                         "à 0,15 m de la main droite, voir mains_ecart_le_long_m) : le manche "
                         "file dans la main avant, qui sert de guide. Glissade animée.",
                         "Pied avant avancé de 0,10 m (levé 0,36 → 0,50 s, posé avant le "
                         "contact), ramené entre 1,12 et 1,34 s ; talon arrière levé à la "
                         "poussée."],
    "kame_lance_percee": ["Même glissade de la main gauche que l'estoc (0,30 m → 0,09 m) ; "
                          "pied avant avancé de 0,23 m puis ramené, talon arrière levé (22°)."],
    "kame_lance_balayage": ["Arc utile de la pointe d'environ 80° (de -42° à droite à +36° à "
                            "gauche) : l'allonge d'un bras d'enfant (0,34 m) limite l'armé.",
                            "Contact à 0,670 s = image 40,2 : aucun échantillon exact ; la lame "
                            "passe l'axe entre les images 40 (0,6667 s) et 41 (0,6833 s)."],
}


def derive_pieds(images):
    """Dérive horizontale max d'un pied tant qu'il reste posé (orteils à moins de 1 cm)."""
    res = {}
    for cote in ("Left", "Right"):
        pire, ancre = 0.0, None
        for im in images:
            x, y, z = im[cote + "ToeBase"]
            if y < 0.012:
                if ancre is None:
                    ancre = (x, z)
                pire = max(pire, ((x - ancre[0]) ** 2 + (z - ancre[1]) ** 2) ** 0.5)
            else:
                ancre = None
        res[cote] = round(pire, 4)
    return res


def retour_garde(images):
    """Écart de pose entre la dernière et la première image (rotation max d'un os, en degrés ;
    déplacement du bassin, en m) et vitesse finale (rotation max entre les deux dernières)."""
    import math

    def angle(q1, q2):
        n = math.sqrt(sum(a * a for a in q1) * sum(b * b for b in q2))
        d = abs(sum(a * b for a, b in zip(q1, q2))) / n
        return math.degrees(2 * math.acos(min(1.0, d)))
    a, z, y = images[0], images[-1], images[-2]
    ecart = max(angle(a[o][1], z[o][1]) for o in a)
    fin = max(angle(y[o][1], z[o][1]) for o in a)
    hips = next(o for o in a if o.endswith("Hips"))
    dep = math.dist(a[hips][0], z[hips][0])
    return {"rotation_max_deg": round(ecart, 3), "bassin_m": round(dep, 4),
            "derniere_image_deg": round(fin, 3)}


def sol(images):
    """Hauteur la plus basse des orteils et des chevilles par rapport à la garde (négatif =
    sous le niveau de garde)."""
    res = {}
    for cote in ("Left", "Right"):
        for os_ in ("ToeBase", "Foot"):
            ref = images[0][cote + os_][1]
            res[cote + os_] = round(min(i[cote + os_][1] for i in images) - ref, 4)
    return res


def main(build, sortie):
    gestes = json.loads((ICI / "gestes.json").read_text())["gestes"]
    verif = json.loads((build / "verif_godot.json").read_text())
    blender = json.loads((build / "controles.json").read_text())
    cuisson = json.loads((build / "cuisson.json").read_text())
    actions = {}
    for nom, g in gestes.items():
        v = verif["animations"][nom]
        ims = v["images"]
        f_contact = g["contact"] * 60
        im_c = ims[round(f_contact)]
        b = blender[nom]
        actions[nom] = {
            "technique": g["technique"],
            "duree_exportee_s": round(v["duree"], 4),
            "contact_s": g["contact"],
            "contact_image": round(f_contact, 2),
            "echantillonnage_ips": 60,
            "images": len(ims),
            "boucle": v["boucle"],
            "pistes_godot": v["pistes"],
            "racine_animee": v["racine_animee"],
            "contact_pointe_godot": im_c["pointe"],
            "contact_fer_godot": im_c["fer"],
            "main_gauche_hors_manche_max_m": max(i["ecart_main_g"] for i in ims),
            "mains_ecart_le_long_m": [min(i["main_g_le_long"] for i in ims),
                                      max(i["main_g_le_long"] for i in ims)],
            "extension_max_bras": round(max(max(x["extension_bras_D"], x["extension_bras_G"])
                                            for x in b), 3),
            "extension_max_jambes": round(max(max(x["extension_jambe_D"], x["extension_jambe_G"])
                                              for x in b), 3),
            "derive_pieds_poses_m": derive_pieds(ims),
            "pieds_sous_la_garde_m": sol(ims),
            "retour_en_garde": retour_garde(cuisson[nom]["images"]),
            "portee_m": im_c["pointe"][2],
            "prise": v.get("prise", "creux"),
            "poignets_max_deg": {k: round(max(abs(x[k]) for x in b), 1) for k in (
                "poignet_flexion_D", "poignet_deviation_D", "poignet_flexion_G",
                "poignet_deviation_G")},
            "cles": [{"t": c["t"], "nom": c["nom"]} for c in g["cles"]],
            "ecarts_au_brief": ECARTS[nom],
        }
    manifeste = {
        "glb": "assets/personnages/kame/kame_lance.glb",
        "blend": "art/animation/kame_lance/kame_lance_travail.blend",
        "squelette": "os mixamorig:* du fichier source (Godot : mixamorig_*), aucun renommé",
        "repere": "Godot : Y en haut, Kamé regarde +Z ; animation sur place, racine fixe",
        "taille_kame_m": 1.35,
        "lance": {"longueur_manche_m": 1.469, "fer_m": 0.254, "os": "RightHand",
                  "echelle": round(1.35 / 1.7, 4),
                  "prises": verif["prises"],
                  "prise_actuelle_du_jeu": {"rotation_deg": [0, 0, -90], "position": [0, 0, 0]}},
        "convention_portee": "portee_m = coordonnée Z (vers l'avant de Kamé, Godot) de la pointe "
                             "du fer à l'image du contact, depuis l'origine de la racine (au sol, "
                             "fixe) ; mesurée sur le GLB relu par Godot avec la prise du geste.",
        "controle_squelette": verif["squelette"],
        "actions": actions,
        "ecarts_communs": ECARTS_COMMUNS,
        "fabrication": "tools/animation/kame_lance/README.md",
    }
    Path(sortie).write_text(json.dumps(manifeste, ensure_ascii=False, indent=2))
    for nom, a in actions.items():
        print(nom, a["duree_exportee_s"], a["contact_s"], a["main_gauche_hors_manche_max_m"],
              a["extension_max_bras"], a["derive_pieds_poses_m"], a["contact_fer_godot"])


if __name__ == "__main__":
    main(Path(sys.argv[1]), sys.argv[2])
