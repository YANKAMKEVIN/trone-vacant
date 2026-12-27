"""Dos de Ndèye : la photo d'origine n'y montrait que des éclats sombres sur la tunique et le pantalon, et un
fourreau gris taché. L'étoffe est relissée d'après ses propres teintes saines, le fourreau repeint en cuir d'après
sa place 3D. Réglages : `dos` de `data/personnages/corps_ndeye.json`. Appelé par corps_ndeye.py."""
from __future__ import annotations

import numpy as np

from corps_aya import grain
from retouche_visage import LUMA, flou
from texture import hex_rgb


def fourreau(pos: np.ndarray, r: dict) -> np.ndarray:
    """Ce qui dépasse derrière le dos : le fourreau et le rouleau qui passe sur l'épaule droite."""
    d = r["dos"]
    y, z = np.array(d["surface"], float).T
    derriere = pos[..., 2] < np.interp(pos[..., 1], y, z) - d["ecart_m"]
    t, s = repere(pos, d)
    long = np.linalg.norm(np.subtract(d["axe"][1], d["axe"][0]))
    epaule = (pos[..., 0] < d["epaule"][0]) & (pos[..., 0] > d["epaule"][1]) & (pos[..., 1] > d["epaule"][2])
    return ((derriere & (np.abs(s) < d["demi_m"])) | epaule) & (t > -0.12) & (t < long + 0.1) & (np.abs(pos[..., 0]) < 0.24)


def repere(pos: np.ndarray, d: dict) -> tuple[np.ndarray, np.ndarray]:
    """(le long, en travers) du fourreau, en mètres depuis l'épaule."""
    a, b = np.array(d["axe"][0], float), np.array(d["axe"][1], float)
    axe = (b - a) / np.linalg.norm(b - a)
    p = pos[..., :2] - a
    return p @ axe, p[..., 0] * axe[1] - p[..., 1] * axe[0]


class Tour:
    """Carte déroulée autour d'un axe vertical (tronc, jambe) : les îlots de la texture ne se touchent pas toujours,
    l'étoffe si. Chaque texel y lit la teinte de ses vrais voisins."""

    def __init__(self, pos: np.ndarray, axe: tuple[float, float], rayon: float, pas: float) -> None:
        angle = np.arctan2(pos[..., 0] - axe[0], -(pos[..., 2] - axe[1]))  # 0 au milieu du dos
        self.u = ((angle + np.pi) * rayon / pas).astype(int)
        self.v = np.clip((pos[..., 1] / pas).astype(int), 0, int(1.7 / pas))
        self.pas, self.forme = pas, (int(1.7 / pas) + 1, int(2 * np.pi * rayon / pas) + 1)

    def carte(self, valeur: np.ndarray, zone: np.ndarray, flou_m: float) -> np.ndarray:
        """Moyenne de [valeur] sur [zone], adoucie sur [flou_m] mètres, relue à la place de chaque texel."""
        i = self.v[zone] * self.forme[1] + self.u[zone]
        n = np.bincount(i, minlength=self.forme[0] * self.forme[1]).reshape(self.forme).astype(float)
        somme = np.bincount(i, valeur[zone], n.size).reshape(self.forme)
        moyen = somme / np.maximum(n, 1)  # une case, une voix : la densité de la texture ne compte pas
        r = max(1, round(flou_m / self.pas))
        bas = flou((n > 0).astype(float), r)
        carte = flou(moyen, r) / np.maximum(bas, 1e-6)
        carte = np.where(bas > 1e-3, carte, np.median(valeur[zone]))
        return carte[self.v, np.minimum(self.u, self.forme[1] - 1)]


def etoffes(image: np.ndarray, pos: np.ndarray, plein: np.ndarray, r: dict, pris: np.ndarray) -> np.ndarray:
    """Tunique et pantalon relissés de dos ; [pris] : peau, liserés, fourreau, laissés à leurs propres couches."""
    d = r["dos"]
    lum, rouge = image @ LUMA, image[..., 0] / np.maximum(image[..., 2], 0.02)
    x, y, dos = np.abs(pos[..., 0]), pos[..., 1], pos[..., 2] < d["devant_z"]
    libre = plein & ~pris
    tour = Tour(pos, (0.0, d["axe_z"]), 0.15, 0.003)
    tunique = libre & (y > d["tunique"][0]) & (y < d["tunique"][1]) & (x < 0.26)
    tunique &= dos | ((y > d["epaules"][0]) & (x > d["epaules"][1]) & ((rouge < 1.0) | ((rouge > 1.22) & (lum > 0.42))))
    cuir = tour.carte(((rouge > d["cuir_rouge"]) & (lum < 0.42)).astype(float), tunique, 0.004) > 0.5
    bosse = pos[..., 2] < d["sac_z"]
    tunique &= ~cuir & ~(bosse & (y < d["sac_y"]) & (pos[..., 0] < -0.05))
    fils = 1 + d["trame"] * grain(plein.shape, 1, 5)
    out = image
    creme = (lum > d["creme"]) & (rouge > 1.02) & (rouge < 1.5)
    out = np.where(tunique[..., None], relisse(image, lum, tour, tunique, creme, fils), out)
    for signe in (1, -1):
        jambe = libre & dos & (y > d["pantalon"][0]) & (y < d["pantalon"][1]) & (pos[..., 0] * signe > 0) & (x < 0.3)
        tour = Tour(pos, (signe * d["jambe"][0], d["jambe"][1]), 0.09, 0.003)
        out = np.where(jambe[..., None], relisse(image, lum, tour, jambe, lum < 0.45, fils), out)
    return out


def relisse(image: np.ndarray, lum: np.ndarray, tour: Tour, zone: np.ndarray, sain: np.ndarray, fils: np.ndarray) -> np.ndarray:
    fond = tour.carte(lum, zone & sain, 0.03)
    # Un éclat tranche sur l'étoffe qui l'entoure : il ne compte pas dans la teinte.
    sain = zone & sain & (lum > 0.85 * fond) & (lum < 1.18 * fond)
    return np.stack([tour.carte(image[..., n], sain, 0.02) for n in range(3)], -1) * fils[..., None]


def cuir_fourreau(pos: np.ndarray, relief: np.ndarray, r: dict, k: float) -> np.ndarray:
    """Cuir brun, arête centrale plus claire, lacet croisé sur la poignée, viroles de laiton."""
    d, c = r["dos"], {n: hex_rgb(t) for n, t in r["teintes"].items()}
    t, s = repere(pos, d)
    long = np.linalg.norm(np.subtract(d["axe"][1], d["axe"][0]))
    forme = pos.shape[:2]
    bombe = 1.12 - 0.42 * np.clip(np.abs(s) / d["demi_m"], 0, 1) ** 2
    matiere = 1 + 0.09 * grain(forme, max(1, round(3 * k)), 11) + 0.07 * grain(forme, max(1, round(14 * k)), 12)
    out = np.ones((*forme, 3)) * c["fourreau"]
    lacet = 0.5 + 0.5 * np.cos(2 * np.pi * (t + 0.4 * np.abs(s)) / 0.016)
    poignee = t < d["poignee_m"]
    out = np.where(poignee[..., None], c["cuir"] * (0.72 + 0.5 * lacet)[..., None], out)
    couture = np.abs(np.abs(s) - 0.62 * d["demi_m"]) < 0.0022
    out = np.where((couture & ~poignee)[..., None], c["fourreau"] * 0.6, out)
    for bord in (d["poignee_m"], 0.86 * long):
        virole = np.abs(t - bord) < 0.011
        trait = np.abs(np.abs(t - bord) - 0.0095) < 0.0022
        out = np.where(virole[..., None], np.where(trait[..., None], c["laiton"] * 0.45, c["laiton"]), out)
    return out * (bombe * matiere * np.clip(1 + 0.1 * relief, 0.8, 1.15))[..., None]


def modeler_bras(chair: np.ndarray, pos: np.ndarray, nrm: np.ndarray, os_: dict, bras: np.ndarray, r: dict) -> np.ndarray:
    """Dessous plus sombre, dessus et muscle plus clairs, pli du coude : le bras n'est plus un tube uni."""
    force = r["peau"]["modele"]
    ombre = np.zeros(pos.shape[:2])
    for cote, signe in (("Left", 1), ("Right", -1)):
        a, b, c = os_[cote + "Arm"], os_[cote + "ForeArm"], os_[cote + "Hand"]
        x = pos[..., 0] * signe
        haut = (x - a[0] * signe) / (b[0] - a[0]) / signe
        bas = (x - b[0] * signe) / (c[0] - b[0]) / signe
        ici = x > 0
        devant = nrm[..., 2]
        muscle = np.exp(-((haut - 0.52) / 0.2) ** 2) * np.clip(devant, 0, 1) * 0.5  # biceps
        muscle += np.exp(-((haut - 0.08) / 0.16) ** 2) * np.clip(nrm[..., 1] + 0.3, 0, 1) * 0.45  # épaule
        muscle += np.exp(-((bas - 0.25) / 0.2) ** 2) * np.clip(nrm[..., 1], 0, 1) * 0.35
        pli = np.exp(-((haut - 1.0) / 0.035) ** 2) * np.clip(devant + 0.2, 0, 1) * 0.55
        pli += np.exp(-((haut - 0.98) / 0.09) ** 2) * np.clip(-devant, 0, 1) * 0.55  # coude
        pli += np.exp(-((haut - 0.27) / 0.05) ** 2) * 0.22  # sous l'épaule
        ombre += ici * (muscle - pli)
    ombre += 0.55 * np.clip(nrm[..., 1], -1, 0.4)
    k = np.where(bras, 1 + force * ombre, 1.0)
    chaud = np.stack([k ** 0.85, k, k ** 1.12], -1)  # l'ombre d'une peau brune reste chaude
    return chair * chaud
