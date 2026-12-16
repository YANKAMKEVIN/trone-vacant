"""Manifeste de livraison : relit gestes.json, la cuisson (Blender) et le contrôle Godot.

python3 manifeste.py <build/kame_lance> <sortie.json>
"""
import json
import sys
from pathlib import Path

ICI = Path(__file__).resolve().parent
ECARTS_COMMUNS = [
    "Prise : la main droite tient le manche dans le creux des doigts. Valeurs proposées pour "
    "l'arme de Kamé : rotation_deg et position ci-dessous (l'attache actuelle du jeu, "
    "[0, 0, -90] et [0, 0, 0], fait traverser le poignet par le manche). Même os RightHand, "
    "même maille, même échelle 1,35 / 1,70. En attente de la décision de Kevin.",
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
    "kame_lance_estoc": ["La main gauche glisse le long du manche pendant la poussée (de 0,30 m à "
                         "0,085 m de la main droite) : la main droite pousse le manche dans la "
                         "main gauche, qui sert de guide. Glissade animée, prise continue."],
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


def main(build, sortie):
    gestes = json.loads((ICI / "gestes.json").read_text())["gestes"]
    verif = json.loads((build / "verif_godot.json").read_text())
    blender = json.loads((build / "controles.json").read_text())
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
                  "prise_proposee": verif["prise_proposee"],
                  "prise_actuelle_du_jeu": {"rotation_deg": [0, 0, -90], "position": [0, 0, 0]}},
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
