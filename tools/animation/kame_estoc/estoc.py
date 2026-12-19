"""Fabrique les clés de kame_lance_estoc (gestes.json) à partir d'estoc.json.

python3 tools/animation/kame_estoc/estoc.py
Chaque canal passe par garde → charge → contact → fixation → retrait → garde à ses propres
instants : le bassin part et arrive avant le buste, qui précède la lance (la poussée vient des
jambes). Les courbes de segment donnent le rythme : préparation et récupération douces, poussée
qui accélère jusqu'au contact, freinage court juste après. Pur Python : testable sans Blender.
"""
import copy
import json
import math
from pathlib import Path

ICI = Path(__file__).resolve().parent
GESTES = ICI.parent / "kame_lance" / "gestes.json"
NOM = "kame_lance_estoc"
ORDRE = ("garde", "charge", "contact", "fixation", "retrait", "garde")


def courbe(nom, u):
    """doux, lineaire, accelere[:puissance], freine[:puissance]."""
    u = min(1.0, max(0.0, u))
    nom, _, puissance = nom.partition(":")
    k = float(puissance or 2.4)
    if nom == "doux":
        return 0.5 - 0.5 * math.cos(math.pi * u)
    if nom == "accelere":  # départ lent (fin de la charge), vitesse maximale au contact
        return u ** k
    if nom == "freine":  # arrêt court après le contact
        return 1 - (1 - u) ** k
    return u


def melanger(a, b, k):
    if isinstance(a, dict):
        return {c: melanger(a.get(c, b.get(c)), b.get(c, a.get(c)), k) for c in set(a) | set(b)}
    if isinstance(a, list):
        return [melanger(x, y, k) for x, y in zip(a, b)]
    return a + (b - a) * k


def _neutre(canal, garde):
    """Valeur de garde d'un canal (la garde propre à l'estoc ; absents : zéro)."""
    if canal in garde:
        return copy.deepcopy(garde[canal])
    return {"avance": 0} if canal.startswith("epaule") else {}



def valeur(canal, regle, poses, garde, courbes, t):
    courbes = regle.get("courbes", courbes)
    etapes = [_neutre(canal, garde) if n == "garde" else
              poses[n].get(canal, _neutre(canal, garde)) for n in ORDRE]
    inst = regle["instants"]
    if isinstance(etapes[0], list) and not (inst[0] < t < inst[-1]):
        return copy.deepcopy(etapes[0] if t <= inst[0] else etapes[-1])
    if t <= inst[0]:
        v = copy.deepcopy(etapes[0])
    elif t >= inst[-1]:
        v = copy.deepcopy(etapes[-1])
    else:
        i = max(j for j in range(len(inst) - 1) if inst[j] <= t)
        u = (t - inst[i]) / (inst[i + 1] - inst[i])
        a, b = etapes[i], etapes[i + 1]
        if isinstance(a, list):
            return melanger(a, b, courbe(courbes[i], u))
        a = {**{k: (0 if not isinstance(x, list) else x) for k, x in b.items()}, **a}
        b = {**{k: (0 if not isinstance(x, list) else x) for k, x in a.items()}, **b}
        v = melanger(a, b, courbe(courbes[i], u))
    for cle in ("lever", "lever_retour"):
        lev = regle.get(cle)
        if lev and lev["debut"] < t < lev["fin"]:
            u = (t - lev["debut"]) / (lev["fin"] - lev["debut"])
            v["haut"] = lev["haut"] * math.sin(math.pi * u)
    return v


def cles(spec, garde):
    duree, pas = spec["duree"], spec["pas"]
    instants = sorted({round(i * pas, 4) for i in range(int(round(duree / pas)) + 1)}
                      | {spec["contact"], duree})
    res = []
    for t in instants:
        cle = {"t": t, "nom": "contact" if t == spec["contact"] else f"t{t:.2f}"}
        for canal, regle in spec["canaux"].items():
            cle[canal] = valeur(canal, regle, spec["poses"], garde, spec["courbes"], t)
        res.append(cle)
    res[0]["nom"] = res[-1]["nom"] = "garde"
    return res


def _arrondir(x):
    if isinstance(x, float):
        return round(x, 4)
    if isinstance(x, dict):
        return {k: _arrondir(v) for k, v in x.items()}
    if isinstance(x, list):
        return [_arrondir(v) for v in x]
    return x


def principal():
    spec = json.loads((ICI / "estoc.json").read_text())
    data = json.loads(GESTES.read_text())
    g = data["gestes"][NOM]
    g["duree"], g["contact"] = spec["duree"], spec["contact"]
    g["source"] = "tools/animation/kame_estoc/estoc.json (clés générées par estoc.py)"
    g["prise"] = spec["prise"]
    g["cles"] = _arrondir(cles(spec, spec["poses"]["garde"]))
    GESTES.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n")
    print(NOM, len(g["cles"]), "clés")


if __name__ == "__main__":
    principal()
