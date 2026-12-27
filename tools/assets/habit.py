"""Pièces d'habit et de corps bâties par le calcul autour d'un corps en pose de repos (bras en croix) :
jupe, manches, ceinture, châle, pieds nus en sandales. Chaque pièce est un dictionnaire pos, nrm, uv, w, tri ;
ses poids viennent du corps d'origine, adoucis le long de la pièce (tools/assets/corps_aya.py)."""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
from tete import nearest  # noqa: E402

COTE = 1024


def case(rect: list, u: np.ndarray, v: np.ndarray) -> np.ndarray:
    """(u, v) de 0 à 1 dans le rectangle [rect] (x, y, large, haut en pixels) de l'atlas."""
    x, y, w, h = rect
    return np.stack([(x + 1 + np.clip(u, 0, 1) * (w - 2)) / COTE, (y + 1 + np.clip(v, 0, 1) * (h - 2)) / COTE], -1)


def normales(pos: np.ndarray, tri: np.ndarray) -> np.ndarray:
    """Normales par sommet, soudées aux coutures (sommets au même endroit)."""
    _, soude = np.unique(np.round(pos, 5), axis=0, return_inverse=True)
    soude = soude.reshape(-1)
    face = np.cross(pos[tri[:, 1]] - pos[tri[:, 0]], pos[tri[:, 2]] - pos[tri[:, 0]])
    n = np.zeros((soude.max() + 1, 3))
    for k in range(3):
        np.add.at(n, soude[tri[:, k]], face)
    return (n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12))[soude]


def nappe(grille: np.ndarray, uv: np.ndarray, poids: np.ndarray, envers: bool = False) -> dict:
    """Surface d'une [grille] (rangs, colonnes, 3) ; [envers] retourne les faces."""
    r, c = grille.shape[:2]
    k = (np.arange(r - 1)[:, None] * c + np.arange(c - 1)[None]).reshape(-1)
    tri = np.concatenate([np.stack([k, k + 1, k + c + 1], 1), np.stack([k, k + c + 1, k + c], 1)])
    if envers:
        tri = tri[:, ::-1]
    pos = grille.reshape(-1, 3)
    return {"pos": pos, "nrm": normales(pos, tri), "uv": uv.reshape(-1, 2), "w": poids.reshape(r * c, -1), "tri": tri}


def assembler(pieces: list[dict]) -> dict:
    out: dict = {k: [] for k in ("pos", "nrm", "uv", "w", "tri")}
    n = 0
    for p in pieces:
        for k in out:
            out[k].append(p[k] + n if k == "tri" else p[k])
        n += len(p["pos"])
    return {k: np.concatenate(v) for k, v in out.items()}


def poids_de(grille: np.ndarray, corps: dict, choix: np.ndarray, passes: int, ferme: bool) -> np.ndarray:
    """Poids du sommet le plus proche parmi [choix], adoucis de voisin en voisin sur la grille ;
    [ferme] : la dernière colonne répète la première."""
    r, c = grille.shape[:2]
    source = np.nonzero(choix)[0]
    w = corps["w"][source[nearest(grille.reshape(-1, 3), corps["pos"][source])]].reshape(r, c, -1).astype(float)
    if ferme:
        w = w[:, :-1]
    for _ in range(passes):
        cote = (np.roll(w, 1, 1) + np.roll(w, -1, 1)) if ferme else (
            np.concatenate([w[:, :1], w[:, :-1]], 1) + np.concatenate([w[:, 1:], w[:, -1:]], 1))
        haut = np.concatenate([w[:1], w[:-1]]) + np.concatenate([w[1:], w[-1:]])
        w = (2 * w + cote + haut) / 6
    return np.concatenate([w, w[:, :1]], 1) if ferme else w


def plis(tour: np.ndarray) -> np.ndarray:
    """Relief des plis d'une jupe, de -1 (creux) à 1, périodique sur le [tour] ; irrégulier."""
    a = np.sin(13 * tour + 0.9 * np.sin(2 * tour + 0.4)) + 0.55 * np.sin(8 * tour + 1.7 + 0.6 * np.sin(3 * tour))
    return a / 1.55


def jupe(corps: dict, r: dict, rect: list) -> tuple[dict, dict]:
    """Jupe évasée, et sa doublure sombre vue par le bas. Profil : (hauteur, demi-largeur, devant, dos)."""
    prof = np.array(r["profil"], float)
    n, rangs = r["colonnes"], r["rangs"]
    y = np.linspace(prof[0, 0], prof[-1, 0], rangs)
    lx, lf, lb = (np.interp(-y, -prof[:, 0], prof[:, k]) for k in (1, 2, 3))
    tour = np.linspace(-np.pi, np.pi, n + 1)
    ampleur = np.interp(-y, [-prof[0, 0], -prof[-1, 0]], r["plis_m"])
    s, c = np.sin(tour), np.cos(tour)
    creux = ampleur[:, None] * plis(tour)[None]
    x = (lx[:, None] + creux) * s
    z = np.where(c > 0, lf[:, None], lb[:, None]) * c + creux * c + r["centre_z"]
    g = np.stack([x, np.repeat(y[:, None], n + 1, 1), z], -1)
    choix = (corps["pos"][:, 1] < 1.12) & (corps["pos"][:, 1] > 0.24) & (np.abs(corps["pos"][:, 0]) < 0.3)
    w = poids_de(g, corps, choix, 4, True)
    v = (y[0] - y) / (y[0] - y[-1])
    uv = case(rect, (tour[None] / (2 * np.pi) + 0.5).repeat(rangs, 0), v[:, None].repeat(n + 1, 1))
    dehors = nappe(g, uv, w, True)
    # Doublure : trois rangs presque à plat, au ras de l'ourlet (plus haute, elle le perçait à la marche) ; jamais de jour sous l'ourlet.
    bas = g[-1]
    serre = [(0.975, 0.004), (0.7, 0.03), (0.15, 0.05)]
    d = np.stack([np.stack([bas[:, 0] * k, bas[:, 1] + h, bas[:, 2] * k], -1) for k, h in serre])
    uvd = np.repeat(np.repeat(np.array(r["doublure_uv"])[None, None], 3, 0), n + 1, 1)
    return dehors, nappe(d, uvd, np.repeat(w[-1:], 3, 0))


def manche(corps: dict, r: dict, rect: list, cote: float, doublure: list) -> list[dict]:
    """Manche large du côté [cote] (1 : gauche). Profil : (x, centre y, centre z, rayon)."""
    prof = np.array(r["profil"], float)
    n, rangs = r["colonnes"], r["rangs"]
    x = np.linspace(prof[0, 0], prof[-1, 0], rangs)
    cy, cz, ray = (np.interp(x, prof[:, 0], prof[:, k]) for k in (1, 2, 3))
    a = np.linspace(0, 2 * np.pi, n + 1)
    t = (x - x[0]) / (x[-1] - x[0])
    relief = r["plis_m"] * t[:, None] * np.sin(5 * a + 0.8)[None]
    # Plis en travers à la saignée du coude.
    relief = relief + 0.0035 * np.exp(-((t - 0.55) / 0.16) ** 2)[:, None] * np.sin(t * 70)[:, None]
    rr = ray[:, None] + relief
    g = np.stack([np.repeat(cote * x[:, None], n + 1, 1), cy[:, None] + rr * np.sin(a), cz[:, None] + rr * np.cos(a)], -1)
    choix = (corps["pos"][:, 0] * cote > 0.12) & (corps["pos"][:, 0] * cote < 0.64) & (corps["pos"][:, 1] > 1.2)
    w = poids_de(g, corps, choix, 4, True)
    uv = case(rect, (a[None] / (2 * np.pi)).repeat(rangs, 0), t[:, None].repeat(n + 1, 1))
    dedans = np.stack([g[-1] * [1, 0, 0] + np.stack([a * 0, cy[-1] + (rr[-1] * k) * np.sin(a),
                       cz[-1] + (rr[-1] * k) * np.cos(a)], -1) - np.array([cote * h, 0, 0])
                       for k, h in ((0.97, 0.0), (0.86, 0.06), (0.3, 0.1))])
    uvd = np.repeat(np.repeat(np.array(doublure)[None, None], 3, 0), n + 1, 1)
    return [nappe(g, uv, w, cote > 0), nappe(dedans, uvd, np.repeat(w[-1:], 3, 0), cote > 0)]


def ceinture(jupe_: dict, r: dict, colonnes: int, uv: list) -> dict:
    """Fine ceinture d'étoffe posée sur le haut de la jupe (son premier rang)."""
    haut = jupe_["pos"][:colonnes + 1]
    w = jupe_["w"][:colonnes + 1]
    n = haut * [1, 0, 1]
    n = n / np.linalg.norm(n, axis=1, keepdims=True)
    coupe = [(0.5, -0.004), (0.5, 0.006), (0.0, 0.0085), (-0.5, 0.006), (-0.5, -0.004)]
    g = np.stack([haut + n * e + [0, r["haut_m"] * k + r["pose_m"], 0] for k, e in coupe])
    u = np.stack([np.full(len(haut), uv[0]), np.full(len(haut), uv[1])], -1)
    return nappe(g, np.repeat(u[None], len(coupe), 0), np.repeat(w[None], len(coupe), 0), True)


def touches(origines: np.ndarray, d: np.ndarray, pos: np.ndarray, tri: np.ndarray) -> np.ndarray:
    """Distance au premier triangle touché depuis chaque origine dans la direction [d] (inf sinon)."""
    a, e1, e2 = pos[tri[:, 0]], pos[tri[:, 1]] - pos[tri[:, 0]], pos[tri[:, 2]] - pos[tri[:, 0]]
    h = np.cross(d, e2)
    det = (e1 * h).sum(1)
    inv = 1 / np.where(np.abs(det) < 1e-12, 1e-12, det)
    out = np.full(len(origines), np.inf)
    for i, o in enumerate(origines):
        s = o - a
        u = (s * h).sum(1) * inv
        q = np.cross(s, e1)
        v, t = (q @ d) * inv, (e2 * q).sum(1) * inv
        ok = (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 0)
        if ok.any():
            out[i] = t[ok].min()
    return out


def chale(dessous: dict, r: dict, rect: list) -> dict:
    """Châle posé sur l'épaule gauche : pan de devant, épaule, pan du dos. Le corps habillé [dessous]
    est relu en éventail autour de l'axe de l'épaule, puis tendu : l'étoffe tombe, elle ne moule pas."""
    n, m = r["colonnes"], r["rangs"]
    k = np.linspace(0, 1, n)
    axe_y, axe_z = r["axe"]
    # Chemin d'une colonne : devant du bas vers l'épaule, éventail au-dessus, puis le dos.
    bas_f, bas_d = r["bas_devant"], r["bas_dos"]
    grille = np.zeros((m, n, 3))
    mf, me = r["rangs_devant"], r["rangs_epaule"]
    md = m - mf - me
    for j, q in enumerate(k):
        x_ep = r["epaule_x"][0] + (r["epaule_x"][1] - r["epaule_x"][0]) * q
        x_f = r["devant_x"][0] + (r["devant_x"][1] - r["devant_x"][0]) * q
        x_d = r["dos_x"][0] + (r["dos_x"][1] - r["dos_x"][0]) * q
        rang = 0
        for y in np.linspace(bas_f, axe_y, mf, endpoint=False):
            f = ((y - bas_f) / (axe_y - bas_f)) ** 1.5
            x = x_f + (x_ep - x_f) * f
            t = touches(np.array([[x, y, 0.5]]), np.array([0, 0, -1.0]), dessous["pos"], dessous["tri"])[0]
            grille[rang, j] = [x, y, 0.5 - t]
            rang += 1
        for a in np.linspace(0, np.pi, me):
            d = np.array([0, np.sin(a), np.cos(a)])
            o = np.array([[x_ep, axe_y, axe_z]]) + d * 0.6
            t = touches(o, -d, dessous["pos"], dessous["tri"])[0]
            grille[rang, j] = o[0] - d * t
            rang += 1
        for y in np.linspace(axe_y, bas_d, md + 1)[1:]:
            f = ((y - bas_d) / (axe_y - bas_d)) ** 1.5
            x = x_d + (x_ep - x_d) * f
            t = touches(np.array([[x, y, -0.6]]), np.array([0, 0, 1.0]), dessous["pos"], dessous["tri"])[0]
            grille[rang, j] = [x, y, -0.6 + t]
            rang += 1
    # Tendu : la profondeur d'un pan ne rentre jamais dans un creux plus vite qu'elle ne tombe.
    def tendre(z: np.ndarray, pente: float) -> np.ndarray:
        z = z.copy()
        for i in range(1, len(z)):
            z[i] = np.maximum(z[i], z[i - 1] - pente)
        return z
    f = grille[:mf][::-1]
    f[..., 2] = tendre(f[..., 2], 0.004)
    d = grille[mf + me:]
    d[..., 2] = -tendre(-d[..., 2], 0.004)
    corps_ = grille.copy()
    for _ in range(4):  # lissé, sans jamais repasser sous le corps
        doux = grille.copy()
        doux[1:-1] = (grille[:-2] + 2 * grille[1:-1] + grille[2:]) / 4
        doux[:, 1:-1] = (doux[:, :-2] + 2 * doux[:, 1:-1] + doux[:, 2:]) / 4
        doux[:mf, :, 2] = np.maximum(doux[:mf, :, 2], corps_[:mf, :, 2])
        doux[mf + me:, :, 2] = np.minimum(doux[mf + me:, :, 2], corps_[mf + me:, :, 2])
        for q in range(mf, mf + me):
            ici, la = (np.hypot(x[q, :, 1] - axe_y, x[q, :, 2] - axe_z) for x in (doux, corps_))
            k_ = np.maximum(la / np.maximum(ici, 1e-6), 1)[:, None]
            doux[q, :, 1:] = [axe_y, axe_z] + (doux[q, :, 1:] - [axe_y, axe_z]) * k_
        grille = doux
    nrm = nappe(grille, np.zeros((m, n, 2)), np.zeros((m, n, 1)))["nrm"].reshape(m, n, 3)
    if nrm[mf // 2, n // 2, 2] < 0:
        nrm = -nrm
    tombe = np.abs(np.linspace(-1, 1, m))[:, None]
    relief = r["epais_m"] + r["plis_m"] * (0.5 + 0.5 * tombe) * (0.5 + 0.5 * np.cos(k[None] * np.pi * 2 * r["plis"] + 0.5 * tombe))
    relief[:, [0, -1]] = r["lisiere_m"]  # les lisières reviennent près du corps : pas de tranche ouverte
    pos = grille + nrm * relief[..., None]
    w = poids_de(pos, dessous, np.ones(len(dessous["pos"]), bool), 3, False)
    uv = case(rect, np.linspace(0, 1, m)[:, None].repeat(n, 1), k[None].repeat(m, 0))
    out = nappe(pos, uv, w)
    if out["nrm"].reshape(m, n, 3)[mf // 2, n // 2, 2] < 0:
        out = nappe(pos, uv, w, True)
    return out
