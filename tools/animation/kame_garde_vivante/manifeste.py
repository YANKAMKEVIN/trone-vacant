"""Manifeste de livraison des gardes vivantes : relit gardes.json, l'analyse Blender, le contrôle
Godot et calcule les empreintes. Tout contrôle absent est écrit « non mesuré ».

python3 manifeste.py <build/kame_garde_vivante> <sortie.json> <commit_depart> [commit_livraison]
"""
import hashlib
import json
import subprocess
import sys
from pathlib import Path

ICI = Path(__file__).resolve().parent
DEPOT = ICI.parents[2]
sys.path.insert(0, str(ICI))
import analyse  # noqa: E402

ENVELOPPES = {  # [D] du brief : (clé d'analyse, champ, plafond, unité)
    "bassin_vertical": ("bassin_vertical_z_m", "totale", 0.008, "m"),
    "bassin_lateral": ("bassin_lateral_x_m", "totale", 0.012, "m"),
    "sternum_vertical": ("sternum_vertical_z_m", "totale", 0.006, "m"),
    "epaule_D_rotation_locale": ("epaule_locale_D_deg", "valeur", 2.0, "deg"),
    "epaule_G_rotation_locale": ("epaule_locale_G_deg", "valeur", 2.0, "deg"),
    "pointe_transversal": ("pointe_transversal_m", "valeur", 0.020, "m"),
}


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def version(cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True).stdout.splitlines()[0].strip()
    except (OSError, IndexError):
        return "non mesuré"


def _ok(v, plafond):
    return "respectée" if v <= plafond else "DÉPASSÉE"


def clip_manifeste(nom, clip, a, g):
    env = {}
    for k, (cle, champ, plafond, unite) in ENVELOPPES.items():
        v = a[cle][champ] if champ == "totale" else a[cle]["valeur"]
        info = a[cle] if champ == "valeur" else a[cle]["max"]
        env[k] = {"mesure": v, "plafond": plafond, "unite": unite, "etat": _ok(v, plafond),
                  "image": info.get("image"), "t": info.get("t")}
    pg = g.get("paume_axe_max_m", {}) if g else {}
    for cote in ("D", "G"):
        v = pg.get(cote)
        env["paume_axe_manche_equipe_" + cote] = (
            {"mesure": v, "plafond": 0.005, "unite": "m", "t": pg.get("t_" + cote),
             "etat": "respectée" if v < 0.005 else "DÉPASSÉE",
             "methode": "Godot, GLB réimporté, attache du jeu sur RightHand, images et demi-images"}
            if v is not None else "non mesuré")
        sem = a["semelles"][cote]
        env["semelle_derive_" + cote] = {"mesure": sem["derive_max_m"], "plafond": 0.002, "unite": "m",
                                         "image": sem["image"], "sommets_de_semelle": sem["sommets"],
                                         "etat": _ok(sem["derive_max_m"], 0.002),
                                         "methode": "sommets déformés de la semelle (maillage kame.glb), Blender"}
    bo = a["boucle"]
    env["boucle_blender"] = dict(bo, plafond_m=0.0005, plafond_deg=0.5,
                                 etat=_ok(bo["ecart_position_m"], 0.0005) if bo["ecart_angle_deg"] <= 0.5 else "DÉPASSÉE")
    if g:
        env["boucle_godot"] = g["boucle"]
        env["raccord_attaque_godot"] = g["raccord_attaque"]
    return {
        "lot": clip["lot"], "duree_s": clip["duree"], "fps": 60,
        "echantillons": round(clip["duree"] * 60) + 1, "prise": clip["prise"],
        "technique": clip["technique"], "attaque_source": clip["source"], "usage": clip["usage"],
        "boucle_declaree": True,
        "boucle_note": "Boucle déclarée ici, pas par un indicateur glTF (Godot relit loop_mode 0) : mode de lecture à fixer par Codex après réimport.",
        "intentions": clip.get("intentions"), "pas": clip.get("pas"),
        "enveloppes": env,
        "poignets": {c: a[f"poignet_flexion_{c}_deg"] for c in ("D", "G")},
        "poignets_deviation": {c: a[f"poignet_deviation_{c}_deg"] for c in ("D", "G")},
        "coudes_genoux": {k: a[k] for k in ("coude_D", "coude_G", "genou_D", "genou_G")},
        "intrusions_marge_m": {k: a[f"intrusion_{k}_marge_m"] for k in ("main_D", "main_G", "manche")},
        "contact_doigts_manche": {c: {"enfoncement_max_m": a[f"enfoncement_main_{c}_m"],
                                      "sommets_a_plus_de_1mm": a[f"sommets_main_dedans_{c}"]}
                                  for c in ("D", "G")},
        "excursions_m": {k: a[k] for k in a if k.startswith(("bassin_", "sternum_", "tete_"))},
        "raccord_attaque_blender": a["reference_attaque"],
        "godot": g or "non mesuré",
    }


def principal(build, sortie, depart, livraison):
    data = json.loads((ICI / "gardes.json").read_text())
    ana = analyse.principal(build)
    verif = json.loads((build / "verif_godot.json").read_text()) if (build / "verif_godot.json").exists() else {}
    sources = {p: sha(DEPOT / p) for p in ("assets/personnages/kame/kame.glb",
                                         "assets/personnages/kame/kame_lance.glb")}
    attendu = {"assets/personnages/kame/kame.glb": "79c2b0d252409057727aa9f8eafbd806d8adb0f2c834a13c2ede6410774934b9",
               "assets/personnages/kame/kame_lance.glb": "39817126be439d018a763d7c6b0f5462497ce2a15c945c1f141184c2c5467192"}
    art = DEPOT / "art/animation/kame_garde_vivante"
    man = {
        "_doc": "Candidat de gardes vivantes de Kamé enfant. Ne remplace aucun GLB actif ; aucune activation implicite.",
        "commit_depart": depart, "commit_livraison": livraison or "voir le message de livraison",
        "branche": "claude/kame-garde-vivante",
        "versions": {"blender": version(["blender", "-b", "--factory-startup", "-noaudio", "--version"]),
                     "godot": verif.get("godot", "non mesuré")},
        "sources": {p: {"sha256": h, "attendu": attendu[p], "inchange": h == attendu[p]} for p, h in sources.items()},
        "candidat": {p.name: sha(p) for p in (art / "kame_gardes.glb", art / "kame_gardes_travail.blend") if p.exists()},
        "maillage": "kame.glb actif, poids d'origine (jupe.corriger NON appliqué) ; le GLB candidat ne sert que pour ses animations",
        "repere": "Godot Y haut, avant du personnage +Z (vérifié : pointe à z > 0,5 m dans Godot) ; aucune rotation corrective ajoutée",
        "squelette": verif.get("squelette", "non mesuré"),
        "attaches_jeu": verif.get("attaches", "non mesuré"),
        "provenance": "Mouvement posé à la main sur les contrôleurs de Kamé (gardes.json, courbes.py) ; aucune donnée Mixamo utilisée ni reciblée.",
        "pistes": "quaternions continus sur les os, position du bassin seule ; aucune piste d'échelle, de caméra, de lumière ou de contrôleur ; racine non animée",
        "clips": {},
        "non_mesure": [
            "Lecture dans la caméra de combat et dans la cour (capture native) : travail de Codex.",
            "Entrée en attaque depuis 0 / 0,25 / 0,5 / 0,75 et changement de prise en jeu : non testés (le dépôt ne lit pas encore ces boucles).",
            "Vitesses ×1,5 / ×2 et mouvements réduits en jeu.",
            "Téléphone : aucune validation (demandé).",
        ],
    }
    for nom, clip in data["clips"].items():
        if nom in ana:
            man["clips"][nom] = clip_manifeste(nom, clip, ana[nom], verif.get("clips", {}).get(nom))
    Path(sortie).write_text(json.dumps(man, indent=1, ensure_ascii=False))
    print("MANIFESTE", sortie)


if __name__ == "__main__":
    a = sys.argv[1:]
    principal(Path(a[0]), a[1], a[2], a[3] if len(a) > 3 else None)
