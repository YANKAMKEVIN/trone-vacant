"""Courbes de la garde vivante et des transferts de pas : pur Python, testable sans Blender.

Chaque clip de gardes.json part de la pose t=0 de son attaque (clé « garde » de gestes.json) et
lui ajoute des décalages par canal. Un canal additionne des contributions
{signal, amp, retard} : le signal est périodique sur la durée du clip, nul à t=0 (donc
première et dernière poses = pose de référence) et normalisé à une crête de 1. Le retard
(secondes) décale un canal derrière un autre (bassin → sternum → épaules → lance).
"""
import copy
import json
import math
from pathlib import Path

ICI = Path(__file__).resolve().parent
DEPOT = ICI.parents[2]
GESTES = DEPOT / "tools/animation/kame_lance/gestes.json"


def charger():
    return json.loads((ICI / "gardes.json").read_text())


def _brut(harmoniques, u):
    return sum(a * math.sin(2 * math.pi * k * u + math.radians(p)) for k, a, p in harmoniques)


def signal(definition, u, _cache={}):
    """Valeur du signal à la phase u (périodique 1), nulle en u=0, crête |f| = 1."""
    cle = json.dumps(definition)
    if cle not in _cache:
        h = definition["harmoniques"]
        base = _brut(h, 0.0)
        crete = max(abs(_brut(h, i / 2000) - base) for i in range(2000)) or 1.0
        _cache[cle] = (base, crete)
    base, crete = _cache[cle]
    return (_brut(definition["harmoniques"], u % 1.0) - base) / crete


def decalages(clip, signaux, t):
    """{canal: valeur} à l'instant t (secondes) pour un clip de gardes.json."""
    T = clip["duree"]
    res = {}
    for canal, contribs in clip["canaux"].items():
        v = 0.0
        for c in contribs:
            r = c.get("retard", 0.0) / T
            sig = signaux[c["signal"]]
            # retardé mais toujours nul à t=0 : la pose de référence reste exacte au raccord
            v += c["amp"] * (signal(sig, t / T - r) - signal(sig, -r))
        res[canal] = v
    return res


def pose_reference(source):
    """Clé t=0 de l'attaque source, complétée par la garde commune (comme atelier.gestes)."""
    data = json.loads(GESTES.read_text())
    complete = copy.deepcopy(data["garde"])
    complete.update(copy.deepcopy(data["gestes"][source]["cles"][0]))
    return complete


def _ajouter(d, chemin, v):
    """chemin « bassin.tourne », « bassin.loc.2 », « lance.pos.0 » : ajoute v à la valeur."""
    parties = chemin.split(".")
    for p in parties[:-1]:
        if p.isdigit():
            d = d[int(p)]
        else:
            if p not in d:
                d[p] = [0.0, 0.0, 0.0] if p in ("loc", "pos") else {}
            d = d[p]
    fin = parties[-1]
    if fin.isdigit():
        d[int(fin)] = d[int(fin)] + v
    else:
        d[fin] = d.get(fin, 0.0) + v


def pied_pas(pas, cote, u):
    """Décalage d'un pied pendant un cycle de pas : (dy, haut, talon) à la phase u.

    Le meneur se déplace sur [0, 0,5], le suiveur sur [0,5, 1] ; chacun de pas["longueur"]
    (signe = sens : -Y avance dans Blender). Trajet adouci, pied levé de pas["lever"] au milieu.
    """
    meneur = pas["meneur"] == cote
    debut = 0.0 if meneur else 0.5
    a, b = debut + pas["marge"], debut + 0.5 - pas["marge"]
    s = min(1.0, max(0.0, (u - a) / (b - a)))
    s_doux = s * s * (3 - 2 * s)
    dy = pas["longueur"] * s_doux
    if not meneur and u < 0.5:
        dy = 0.0
    en_l_air = 0.0 < s < 1.0 and a <= u <= b
    haut = pas["lever"] * math.sin(math.pi * s) if en_l_air else 0.0
    talon = pas["talon"] * math.sin(math.pi * s) if en_l_air else 0.0
    return dy, haut, talon


def cle(clip, signaux, t, ref=None):
    """Clé complète (format gestes.json) du clip à l'instant t, hors lance suiveuse."""
    k = copy.deepcopy(ref or pose_reference(clip["source"]))
    for canal, v in decalages(clip, signaux, t).items():
        _ajouter(k, canal, v)
    pas = clip.get("pas")
    if pas:
        u = (t / clip["duree"]) % 1.0 if t < clip["duree"] else 1.0
        for cote in ("G", "D"):
            dy, haut, talon = pied_pas(pas, cote, u)
            p = k["pied_" + cote]
            p["pos"] = [p["pos"][0], p["pos"][1] + dy]
            p["haut"] = p.get("haut", 0.0) + haut
            p["talon"] = p.get("talon", 0.0) + talon
        # trajet de démonstration : bassin et lance avancent avec les appuis (retiré à l'export)
        avance = pas["longueur"] * (u + pas["houle"] * math.sin(4 * math.pi * u) / (4 * math.pi))
        _ajouter(k, "bassin.loc.1", avance)
        _ajouter(k, "lance.pos.1", avance)
        k["_avance_demo"] = avance
    return k
