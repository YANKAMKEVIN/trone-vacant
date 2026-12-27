"""Couture de deux morceaux de tête (reprise_personnage.py) : le visage et le cou d'un personnage, le crâne et
les oreilles d'un autre. Chacun est coupé net le long d'une courbe lisse ; une bande de peau galbée va d'un
bord à l'autre et reprend leurs sommets mêmes : ni fente, ni dents de scie. Calculé, sans génération."""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
from meches import unit  # noqa: E402

CLES = ("pos", "nrm", "uv", "w")
NUES = ("pos", "nrm", "w")
TOURS = 720


def polaire(d: np.ndarray, pole: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """(tour, écart) en degrés de chaque direction autour de [pole], l'arrière du crâne."""
    cote = unit(np.cross([0.0, 1.0, 0.0], pole))
    haut = np.cross(pole, cote)
    return np.degrees(np.arctan2(d @ cote, d @ haut)) % 360, np.degrees(np.arccos(np.clip(d @ pole, -1, 1)))


def direction(tour: np.ndarray, ecart: np.ndarray, pole: np.ndarray) -> np.ndarray:
    cote = unit(np.cross([0.0, 1.0, 0.0], pole))
    haut = np.cross(pole, cote)
    a, b = np.radians(tour)[..., None], np.radians(ecart)[..., None]
    return np.cos(b) * pole + np.sin(b) * (np.sin(a) * cote + np.cos(a) * haut)


def courbe(dedans, pole: np.ndarray, lisse: float) -> np.ndarray:
    """Écart au [pole] (un par demi-degré de tour) où commence le visage [dedans], arrondi sur [lisse] degrés."""
    tour = np.arange(TOURS) * 360 / TOURS
    ecart = np.arange(20, 175, 0.5)
    d = direction(np.repeat(tour[:, None], len(ecart), 1), np.repeat(ecart[None], TOURS, 0), pole)
    bord = ecart[(dedans(d) > 0).argmax(1)]
    k = np.arange(-TOURS // 2, TOURS // 2) * 360 / TOURS
    noyau = np.fft.fft(np.fft.ifftshift(np.exp(-(k / lisse) ** 2)))
    return np.real(np.fft.ifft(np.fft.fft(bord) * noyau)) / np.real(noyau[0])


def lire_courbe(c: np.ndarray, tour: np.ndarray) -> np.ndarray:
    return np.interp(tour % 360, np.arange(TOURS + 1) * 360 / TOURS, np.append(c, c[0]))


def couper(piece: dict, f: np.ndarray) -> tuple[dict, np.ndarray]:
    """[piece] où f > 0, ses triangles tranchés sur la ligne f = 0 : (morceau, arêtes de la coupe)."""
    tri, dans = piece["tri"], f > 0
    n = dans[tri].sum(1)
    neufs, sources, arete, bords = [tri[n == 3]], [], {}, []

    def point(a: int, b: int) -> int:
        cle = (a, b) if a < b else (b, a)
        if cle not in arete:
            arete[cle] = len(f) + len(sources)
            t = f[cle[0]] / (f[cle[0]] - f[cle[1]])
            sources.append((cle[0], cle[1], t))
        return arete[cle]

    for t in tri[(n == 1) | (n == 2)]:
        seul = int(np.flatnonzero(dans[t] == (dans[t].sum() == 1))[0])
        a, b, c = np.roll(t, -seul)
        ab, ac = point(a, b), point(a, c)
        neufs.append(np.array([[a, ab, ac]] if dans[a] else [[ab, b, c], [ab, c, ac]]))
        bords.append((ab, ac))
    s = np.array(sources, float).reshape(-1, 3)
    i, j, k = s[:, 0].astype(int), s[:, 1].astype(int), s[:, 2:]
    out = {c: np.vstack([piece[c], piece[c][i] * (1 - k) + piece[c][j] * k]) for c in CLES if c in piece}
    out["nrm"] = unit(out["nrm"])
    return out | {"tri": np.concatenate(neufs)}, np.array(bords).reshape(-1, 2)


def boucle(piece: dict, bords: np.ndarray, centre: np.ndarray) -> np.ndarray:
    """Sommets de la chaîne fermée la plus loin du [centre], dans l'ordre (un par place) : ces têtes ont une
    seconde peau à l'intérieur, coupée elle aussi."""
    _, premier, place = np.unique(np.round(piece["pos"], 6), axis=0, return_index=True, return_inverse=True)
    place = place.reshape(-1)
    voisins: dict[int, set] = {}
    for a, b in place[bords]:
        if a != b:
            voisins.setdefault(a, set()).add(b)
            voisins.setdefault(b, set()).add(a)
    libres, meilleure, loin = set(voisins), [], 0.0
    while libres:
        depart = min(libres)
        chaine, vus = [depart], {depart}
        while True:
            suite = [v for v in voisins[chaine[-1]] if v not in vus]
            if not suite:
                break
            chaine.append(suite[0])
            vus.add(suite[0])
        libres -= vus
        rayon = float(np.median(np.linalg.norm(piece["pos"][premier[np.array(chaine)]] - centre, axis=1)))
        if len(chaine) > 60 and chaine[0] in voisins[chaine[-1]] and rayon > loin:
            meilleure, loin = chaine, rayon
    return premier[np.array(meilleure, int)]


def peau_du_bord(piece: dict, ids: np.ndarray) -> dict:
    """La seule peau que borde la boucle [ids] : la seconde, à l'intérieur, ne se voit jamais."""
    _, place = np.unique(np.round(piece["pos"], 6), axis=0, return_inverse=True)
    t = place.reshape(-1)[piece["tri"]]
    vus = np.zeros(t.max() + 1, bool)
    vus[place.reshape(-1)[ids]] = True
    while True:
        pris = vus[t].any(1)
        avant = vus.sum()
        vus[t[pris]] = True
        if vus.sum() == avant:
            return piece | {"tri": piece["tri"][pris]}


def ranger(piece: dict, ids: np.ndarray, centre: np.ndarray, pole: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Boucle tournée dans le sens des tours croissants : (sommets, tours, croissants à partir du premier)."""
    tour = polaire(unit(piece["pos"][ids] - centre), pole)[0]
    pas = (np.diff(np.append(tour, tour[0])) + 180) % 360 - 180
    if pas.sum() < 0:
        ids, tour = ids[::-1], tour[::-1]
    k = int(tour.argmin())
    ids, tour = np.roll(ids, -k), np.roll(tour, -k)
    return ids, np.maximum.accumulate(np.where(tour - np.arange(len(tour)) / len(tour) * 360 > 180, 0, tour))


def lacer(a: np.ndarray, ta: np.ndarray, b: np.ndarray, tb: np.ndarray) -> np.ndarray:
    """Triangles entre deux boucles de sommets rangées par tour : chaque sommet des deux bords sert."""
    a, b = np.append(a, a[0]), np.append(b, b[0])
    ta, tb = np.append(ta, ta[0] + 360), np.append(tb, tb[0] + 360)
    i = j = 0
    out = []
    while i < len(a) - 1 or j < len(b) - 1:
        if j == len(b) - 1 or (i < len(a) - 1 and ta[i + 1] <= tb[j + 1]):
            out.append((a[i], a[i + 1], b[j]))
            i += 1
        else:
            out.append((a[i], b[j + 1], b[j]))
            j += 1
    return np.array(out)


def suivre(tour: np.ndarray, valeurs: np.ndarray, ou: np.ndarray) -> np.ndarray:
    """[valeurs] d'une boucle lues aux tours [ou]."""
    t = np.concatenate([tour - 360, tour, tour + 360]) + np.arange(3 * len(tour)) * 1e-9
    v = np.concatenate([valeurs] * 3)
    return np.stack([np.interp(ou, t, v[:, k]) for k in range(v.shape[1])], 1)


def arrondi(valeurs: np.ndarray, passes: int) -> np.ndarray:
    for _ in range(passes):
        valeurs = (np.roll(valeurs, 1, 0) + 2 * valeurs + np.roll(valeurs, -1, 0)) / 4
    return valeurs


def coudre(visage: dict, bords_v: np.ndarray, crane: dict, bords_c: np.ndarray, centre: np.ndarray,
           pole: np.ndarray, r: dict) -> dict:
    """Les deux morceaux et la bande qui les joint.
    Le crâne et la bande, « neufs », n'ont pas encore de carte UV."""
    n_v = len(visage["pos"])
    out = {c: np.vstack([visage[c], crane[c]]) for c in NUES}
    visage = peau_du_bord(visage, boucle(visage, bords_v, centre))
    a, ta = ranger(visage, boucle(visage, bords_v, centre), centre, pole)
    crane = peau_du_bord(crane, boucle(crane, bords_c, centre))
    b, tb = ranger(crane, boucle(crane, bords_c, centre), centre, pole)
    b = b + n_v
    tours = (np.arange(int(r["points"])) + 0.5) * 360 / int(r["points"])
    lu = [{c: suivre(t, out[c][ids], tours) for c in NUES} for ids, t in ((a, ta), (b, tb))]
    for x in lu:  # galbe d'ensemble du bord, pas chaque facette
        x["pente"] = unit(arrondi(x["nrm"], 6))
    corde = lu[1]["pos"] - lu[0]["pos"]
    long = np.linalg.norm(corde, axis=1, keepdims=True)
    tangentes = [unit(corde - x["pente"] * (corde * x["pente"]).sum(1, keepdims=True)) * long for x in lu]
    rangs = int(r["rangs"])
    pos, nrm, w = [], [], []
    for s in np.arange(1, rangs + 1) / (rangs + 1):
        h = 2 * s ** 3 - 3 * s ** 2 + 1, s ** 3 - 2 * s ** 2 + s, -2 * s ** 3 + 3 * s ** 2, s ** 3 - s ** 2
        pos.append(h[0] * lu[0]["pos"] + h[1] * tangentes[0] + h[2] * lu[1]["pos"] + h[3] * tangentes[1])
        nrm.append(unit(lu[0]["pente"] * (1 - s) + lu[1]["pente"] * s))
        w.append(lu[0]["w"] * (1 - s) + lu[1]["w"] * s)
    n = len(out["pos"])
    lignes = np.arange(rangs * len(tours)).reshape(rangs, -1) + n
    bande = [lacer(a, ta, lignes[0], tours)]
    bande += [lacer(lignes[k], tours, lignes[k + 1], tours) for k in range(rangs - 1)]
    bande.append(lacer(lignes[-1], tours, b, tb))
    bande = np.concatenate(bande)
    p = np.vstack([out["pos"], *pos])
    dehors = (np.cross(p[bande[:, 1]] - p[bande[:, 0]], p[bande[:, 2]] - p[bande[:, 0]]) * (p[bande[:, 0]] - centre)).sum()
    if dehors < 0:
        bande = bande[:, ::-1]
    # Lumière de la vraie forme au milieu de la bande, celle des deux morceaux à ses bords.
    vraie = np.zeros_like(p)
    f = np.cross(p[bande[:, 1]] - p[bande[:, 0]], p[bande[:, 2]] - p[bande[:, 0]])
    for k in range(3):
        np.add.at(vraie, bande[:, k], f)
    s = np.repeat(np.arange(1, rangs + 1) / (rangs + 1), len(tours))[:, None]
    milieu = 4 * s * (1 - s)
    nrm = unit(np.vstack(nrm) * (1 - milieu) + unit(vraie[n:]) * milieu)
    return {"pos": p, "nrm": np.vstack([out["nrm"], nrm]), "w": np.vstack([out["w"], *w]),
            "tri": visage["tri"], "neufs": np.concatenate([crane["tri"] + n_v, bande])}


def aretes_du_bord(piece: dict, y: tuple[float, float], large: float) -> np.ndarray:
    """Arêtes portées par un seul triangle (sommets par paires, sens du triangle), entre les hauteurs [y]."""
    _, place = np.unique(np.round(piece["pos"], 5), axis=0, return_inverse=True)
    e = np.concatenate([piece["tri"][:, [0, 1]], piece["tri"][:, [1, 2]], piece["tri"][:, [2, 0]]])
    p = place.reshape(-1)[e]
    _, rang, nombre = np.unique(np.sort(p, 1), axis=0, return_inverse=True, return_counts=True)
    e = e[(nombre[rang.reshape(-1)] == 1) & (p[:, 0] != p[:, 1])]
    q = piece["pos"][e]
    return e[((q[..., 1] > y[0]) & (q[..., 1] < y[1]) & (np.abs(q[..., 0]) < large)).all(1)]


def raccorder_cou(corps: dict, tete: dict, r: dict) -> dict:
    """Même lumière des deux côtés de la jointure tête-corps ([corps] est retouché), et un ourlet de peau
    sous le bord de la tête : ses sommets de plus que ceux du corps laissaient des points à jour."""
    bas, haut = aretes_du_bord(corps, r["y"], r["large"]), aretes_du_bord(tete, r["y"], r["large"])
    ids = np.unique(bas)
    proche = np.unique(haut)
    for i in ids:
        ecart = np.linalg.norm(tete["pos"][proche] - corps["pos"][i], axis=1)
        if ecart.min() < 1e-4:
            corps["nrm"][i] = unit(corps["nrm"][i] + tete["nrm"][proche[ecart.argmin()]])
    a, b = corps["pos"][bas[:, 0]], corps["pos"][bas[:, 1]]
    tete = tete | {"nrm": tete["nrm"].copy()}
    for i in proche:
        t = np.clip(((tete["pos"][i] - a) * (b - a)).sum(1) / ((b - a) ** 2).sum(1), 0, 1)[:, None]
        loin = np.linalg.norm(a + (b - a) * t - tete["pos"][i], axis=1)
        k = int(loin.argmin())
        if loin[k] < 1e-4:
            tete["nrm"][i] = unit(corps["nrm"][bas[k, 0]] * (1 - t[k]) + corps["nrm"][bas[k, 1]] * t[k])
    utile, local = np.unique(haut, return_inverse=True)
    local = local.reshape(-1, 2)
    # Vers le dehors de la peau, à plat : le bord monte et descend autour du cou.
    fuite = np.zeros((len(utile), 3))
    pas = tete["pos"][haut[:, 1]] - tete["pos"][haut[:, 0]]
    for k in range(2):
        np.add.at(fuite, local[:, k], unit(np.cross(pas, tete["nrm"][haut[:, k]])))
    local = local + len(tete["pos"])
    n = len(utile)
    plus = {c: np.vstack([tete[c][utile]] * 2) for c in CLES}
    plus["pos"][n:] += unit(fuite) * r["ourlet_m"] - tete["nrm"][utile] * r["rentre_m"]
    x, y = local[:, 0], local[:, 1]
    tri = np.concatenate([np.stack([y, x, x + n], 1), np.stack([y, x + n, y + n], 1)])
    return {c: np.vstack([tete[c], plus[c]]) for c in CLES} | {"tri": np.vstack([tete["tri"], tri])}
