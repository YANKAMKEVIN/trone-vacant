"""Maxima des mesures Blender (build/.../mesures.json) et continuité de boucle (cuisson.json).

python3 analyse.py <build/kame_garde_vivante> [--json sortie.json]
Chaque maximum est donné avec l'image où il apparaît. Pur Python.
"""
import json
import math
import sys
from pathlib import Path

FPS = 60


def _angle_q(a, b):
    na = math.sqrt(sum(x * x for x in a)) * math.sqrt(sum(x * x for x in b))
    d = min(1.0, abs(sum(x * y for x, y in zip(a, b))) / na)
    return math.degrees(2 * math.acos(d))


def _max(valeurs):
    i = max(range(len(valeurs)), key=lambda k: valeurs[k])
    return {"valeur": round(valeurs[i], 5), "image": i, "t": round(i / FPS, 4)}


def _min(valeurs):
    i = min(range(len(valeurs)), key=lambda k: valeurs[k])
    return {"valeur": round(valeurs[i], 5), "image": i, "t": round(i / FPS, 4)}


def excursion(vals):
    hi, lo = _max(vals), _min(vals)
    return {"totale": round(hi["valeur"] - lo["valeur"], 5), "max": hi, "min": lo}


def analyser_clip(m, images, avance=None):
    ims = m["images"]
    n = len(ims)
    av = avance or [0.0] * n
    res = {}
    # bassin et sternum (trajet de démonstration retiré pour les pas)
    for cle in ("bassin", "sternum", "tete"):
        for i, axe in enumerate(("lateral_x", "avant_y", "vertical_z")):
            vals = [im[cle][i] - (av[k] if i == 1 else 0.0) for k, im in enumerate(ims)]
            res[f"{cle}_{axe}_m"] = excursion(vals)
    for cote in ("D", "G"):
        res["epaule_locale_" + cote + "_deg"] = _max([_angle_q(im["epaule_locale_" + cote], ims[0]["epaule_locale_" + cote]) for im in ims])
        res["epaule_monde_" + cote + "_deg"] = _max([_angle_q(im["epaule_monde_" + cote], ims[0]["epaule_monde_" + cote]) for im in ims])
        res["paume_axe_" + cote + "_m"] = _max([im["paume_axe_" + cote] for im in ims])
        for k in ("poignet_flexion_", "poignet_deviation_"):
            vals = [abs(im[k + cote]) for im in ims]
            res[k + cote + "_deg"] = {"reference": round(vals[0], 3), "max": _max(vals),
                                      "aggravation": round(max(vals) - vals[0], 3)}
        for membre in ("coude_", "genou_"):
            angles = [im[membre + cote][0] for im in ims]
            n0 = ims[0][membre + cote][1]
            dots = [sum(a * b for a, b in zip(im[membre + cote][1], n0)) for im in ims]
            res[membre + cote] = {"angle_min_deg": _min(angles), "angle_max_deg": _max(angles),
                                  "plan_min_dot": _min(dots), "inversion": min(dots) < 0.5}
    # pointe : écart transversal à la position neutre (perpendiculaire à l'axe neutre)
    p0, a0 = ims[0]["pointe"], ims[0]["axe"]
    trans = []
    for k, im in enumerate(ims):
        d = [im["pointe"][i] - p0[i] - (av[k] if i == 1 else 0.0) for i in range(3)]
        le_long = sum(x * y for x, y in zip(d, a0))
        trans.append(math.sqrt(max(0.0, sum(x * x for x in d) - le_long ** 2)))
    res["pointe_transversal_m"] = _max(trans)
    for k in ("main_D", "main_G", "manche"):
        res["intrusion_" + k + "_marge_m"] = _min([im["intrusions"][k] for im in ims])
    for cote in ("D", "G"):
        res["enfoncement_main_" + cote + "_m"] = _max([im["enfoncement_" + cote] for im in ims])
        res["sommets_main_dedans_" + cote] = _max([im["sommets_dedans_" + cote] for im in ims])
    res["semelles"] = semelles(ims)
    res["reference_attaque"] = m["reference"]
    res["boucle"] = boucle(images)
    return res


def semelles(ims, seuil=0.004):
    """Dérive des sommets de semelle tant que le pied est posé (sommet à moins de 4 mm du sol
    de garde) : pour chaque appui continu, écart maximal à sa première image."""
    res = {}
    for cote in ("G", "D"):
        pire, ancre, debut, pire_img = 0.0, None, None, 0
        for k, im in enumerate(ims):
            pts = im["semelles"][cote]
            pose = min(p[2] for p in pts) < seuil
            if pose and ancre is None:
                ancre = pts
            if pose:
                d = max(math.dist(a, b) for a, b in zip(ancre, pts))
                if d > pire:
                    pire, pire_img = d, k
            else:
                ancre = None
        res[cote] = {"derive_max_m": round(pire, 5), "image": pire_img,
                     "sommets": len(ims[0]["semelles"][cote])}
    return res


def boucle(images):
    """Écart première/dernière pose et continuité des vitesses au raccord (par os)."""
    premiere, derniere = images[0], images[-1]
    dp = da = dv = dva = 0.0
    for os_nom in premiere:
        (l0, q0), (ln, qn) = premiere[os_nom], derniere[os_nom]
        dp = max(dp, math.dist(l0, ln))
        da = max(da, _angle_q(q0, qn))
        # vitesse à la sortie (n-1 → n) contre vitesse à l'entrée (0 → 1), image n = image 0
        l1, q1 = images[1][os_nom]
        lm, qm = images[-2][os_nom]
        v_entree = [b - a for a, b in zip(l0, l1)]
        v_sortie = [b - a for a, b in zip(lm, ln)]
        dv = max(dv, math.dist(v_entree, v_sortie) * FPS)
        dva = max(dva, abs(_angle_q(q0, q1) - _angle_q(qm, qn)) * FPS)
    return {"ecart_position_m": round(dp, 6), "ecart_angle_deg": round(da, 4),
            "saut_vitesse_m_s": round(dv, 5), "saut_vitesse_angulaire_deg_s": round(dva, 3)}


def principal(dossier):
    mesures = json.loads((dossier / "mesures.json").read_text())
    cuisson = json.loads((dossier / "cuisson.json").read_text())
    return {nom: analyser_clip(m, cuisson[nom]["images"], cuisson[nom].get("avance_demo"))
            for nom, m in mesures.items()}


if __name__ == "__main__":
    res = principal(Path(sys.argv[1]))
    if "--json" in sys.argv:
        Path(sys.argv[sys.argv.index("--json") + 1]).write_text(json.dumps(res, indent=1, ensure_ascii=False))
    else:
        print(json.dumps(res, indent=1, ensure_ascii=False))
