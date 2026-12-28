"""Pied nu en sandale, modelé par le calcul : jambe, cou-de-pied, cinq orteils et leurs ongles, semelle et
lanières. Pied gauche (+x) ; le droit en est le miroir. Remplace les pieds en sabot des corps générés."""
from __future__ import annotations

import numpy as np

from habit import case, nappe, poids_de

# Sections du pied : z, centre x, demi-largeur, dessus (m), de l'arrière du talon à la racine des orteils.
PIED = np.array([[-0.0945, 0.158, 0.001, 0.028], [-0.093, 0.158, 0.010, 0.040], [-0.088, 0.158, 0.021, 0.056], [-0.074, 0.158, 0.029, 0.074],
                 [-0.050, 0.159, 0.032, 0.088], [-0.020, 0.161, 0.033, 0.084], [0.010, 0.164, 0.036, 0.070],
                 [0.040, 0.168, 0.041, 0.056], [0.068, 0.171, 0.046, 0.045], [0.090, 0.172, 0.047, 0.037],
                 [0.106, 0.172, 0.043, 0.030], [0.114, 0.172, 0.034, 0.022], [0.115, 0.172, 0.001, 0.016]])
# Orteils : racine x, z ; longueur, rayon ; écart latéral du bout.
ORTEILS = [(0.140, 0.098, 0.046, 0.0125, -0.002), (0.1585, 0.104, 0.040, 0.0092, 0.0), (0.1735, 0.101, 0.036, 0.0086, 0.002),
           (0.1875, 0.094, 0.032, 0.0082, 0.004), (0.2005, 0.084, 0.028, 0.0080, 0.006)]
JAMBE = np.array([[0.050, 0.159, -0.046, 0.0315, 0.044], [0.080, 0.159, -0.046, 0.0310, 0.040], [0.100, 0.158, -0.046, 0.0275, 0.0335],
                  [0.130, 0.156, -0.045, 0.026, 0.031], [0.180, 0.152, -0.044, 0.029, 0.035],
                  [0.240, 0.148, -0.044, 0.035, 0.043], [0.330, 0.144, -0.044, 0.042, 0.050]])
SEMELLE = 0.013


def section(z: float) -> np.ndarray:
    return np.array([np.interp(z, PIED[:, 0], PIED[:, k]) for k in range(1, 4)])


def anneau(z: float, n: int, gonfle: float = 0.0) -> np.ndarray:
    """Tour du pied à la profondeur [z] : plat dessous, bombé dessus, plus haut du côté du gros orteil."""
    cx, large, haut = section(z)
    a = np.linspace(0, 2 * np.pi, n + 1)
    c, s = np.cos(a), np.sin(a)
    x = np.sign(c) * np.abs(c) ** 0.85 * (large + gonfle)
    milieu = SEMELLE + (haut - SEMELLE) * 0.36
    y = np.where(s > 0, milieu + s * (haut - milieu + gonfle), milieu + s * (milieu - SEMELLE))
    y = y - np.where(s > 0, s * 0.12 * (haut - SEMELLE) * (x / large), 0)
    return np.stack([cx + x, y, np.full(n + 1, z)], -1)


def pied(corps: dict, cote: float, cases: dict) -> list[dict]:
    """Pièces du pied du côté [cote]. [cases] : rectangles peau, jambe, orteil et points semelle, laniere."""
    choix = (corps["pos"][:, 0] * cote > 0.05) & (corps["pos"][:, 1] < 0.24)
    pieces = []

    def poser(g: np.ndarray, uv: np.ndarray, envers: bool, ferme: bool = True) -> None:
        g = g * [cote, 1, 1]
        pieces.append(nappe(g, uv, poids_de(g, corps, choix, 2, ferme), envers ^ (cote < 0)))

    def uni(g: np.ndarray, nom: str) -> np.ndarray:
        return np.broadcast_to(np.array(cases[nom]), g.shape[:2] + (2,)).copy()

    n = 14
    zs = PIED[:, 0]
    g = np.stack([anneau(z, n) for z in zs])
    u = np.linspace(0, 1, n + 1)
    poser(g, case(cases["pied"], u[None].repeat(len(zs), 0), ((zs - zs[0]) / (zs[-1] - zs[0]))[:, None].repeat(n + 1, 1)), False)
    a = np.linspace(0, 2 * np.pi, 13)
    g = np.stack([np.stack([x + rx * np.cos(a), np.full(13, y), z + rz * np.sin(a)], -1) for y, x, z, rx, rz in JAMBE])
    poser(g, case(cases["jambe"], (a / (2 * np.pi))[None].repeat(len(JAMBE), 0),
                  np.linspace(1, 0, len(JAMBE))[:, None].repeat(13, 1)), True)
    for x, z, long, r, biais in ORTEILS:
        t = np.array([0, 0.3, 0.55, 0.78, 0.93, 1.0])
        grosseur = np.array([0.92, 0.9, 1.0, 0.95, 0.62, 0.08]) * r
        b = np.linspace(0, 2 * np.pi, 9)
        tombe = SEMELLE + r + np.array([0.007, 0.005, 0.002, 0.0, -0.001, -0.002]) * (r / 0.0125)
        g = np.stack([np.stack([x + biais * k + q * np.cos(b), h + q * 0.92 * np.sin(b), np.full(9, z + long * k)], -1)
                      for k, q, h in zip(t, grosseur, tombe)])
        poser(g, case(cases["orteil"], (b / (2 * np.pi))[None].repeat(len(t), 0), t[:, None].repeat(9, 1)), False)
    # Semelle : contour du pied et des orteils, un peu débordant.
    zb = np.array([-0.100, -0.092, -0.070, -0.030, 0.020, 0.060, 0.095, 0.125, 0.146, 0.153])
    gauche = np.array([0.150, 0.133, 0.124, 0.124, 0.124, 0.121, 0.121, 0.123, 0.130, 0.140])
    droite = np.array([0.166, 0.183, 0.193, 0.197, 0.205, 0.217, 0.220, 0.212, 0.190, 0.160])
    dessus = np.stack([np.stack([gauche, np.full(10, SEMELLE), zb], -1), np.stack([droite, np.full(10, SEMELLE), zb], -1)], 1)
    poser(dessus, uni(dessus, "semelle"), False, False)
    tour = np.concatenate([dessus[:, 0], dessus[::-1, 1], dessus[:1, 0]])
    bord = np.stack([tour, tour * [1, 0, 1]])
    poser(bord, uni(bord, "tranche"), True, False)
    # Lanières : cou-de-pied, avant-pied, et l'entre-orteils qui les relie.
    for z0, z1 in ((0.004, 0.018), (0.060, 0.076)):
        g = np.stack([anneau(z0, n, -0.002), anneau(z0, n, 0.0032), anneau(z1, n, 0.0032), anneau(z1, n, -0.002)])[:, :n // 2 + 1]
        poser(g, uni(g, "laniere"), False, False)
    ligne = [(0.150, 0.112), (0.153, 0.096), (0.158, 0.080), (0.163, 0.062)]
    g = []
    for x, z in ligne:
        cx, large, haut = section(z)
        y = haut + 0.0065 - 0.12 * (haut - SEMELLE) * (x - cx) / large - 0.2 * (haut - SEMELLE) * ((x - cx) / large) ** 2
        g.append([[x - 0.0065, y - 0.01, z], [x - 0.004, y, z], [x + 0.004, y, z], [x + 0.0065, y - 0.01, z]])
    g = np.array(g)
    poser(g, uni(g, "laniere"), False, False)
    return pieces
