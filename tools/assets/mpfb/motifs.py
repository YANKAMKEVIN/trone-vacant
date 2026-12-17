"""Motifs de Kamé enfant composés en numpy sur des cartes cuites (position P, normale N, attribut G),
toutes en mètres dans le repère Blender (Z haut, -Y devant, +X côté gauche de Kamé).
Couleurs sRGB en [0, 1]. Chaque fonction rend une image (H, W, 3).
"""
import numpy as np


def srgb(*c):
    return np.array(c, np.float32) / 255.0


def lisse(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def bruit(P, echelle, graine=0, n=6):
    """Bruit doux en 3D (somme de sinus dans des directions tirées) dans [-1, 1]."""
    r = np.random.default_rng(graine)
    acc = np.zeros(P.shape[:2], np.float32)
    for _ in range(n):
        d = r.normal(size=3); d /= np.linalg.norm(d)
        acc += np.sin(np.nan_to_num(P) @ d * echelle * r.uniform(0.6, 1.6) + r.uniform(0, 6.3))
    return acc / n


def melange(fond, coul, m):
    return fond * (1 - m[..., None]) + coul * m[..., None]


def galon(d, s, largeur, pas, or_, fond):
    """Bande dorée à triangles : d = distance au bord (m), s = abscisse le long du bord (m)."""
    dn = d / largeur
    dedans = (dn >= 0) & (dn <= 1)
    f = np.abs(np.mod(s / pas, 1.0) - 0.5) * 2
    inner = (dn - 0.16) / 0.68
    tri = (dn > 0.16) & (dn < 0.84) & (f < inner)
    m = dedans.astype(np.float32)
    coul = np.where(tri[..., None], fond, or_)
    return m, coul


def peau(P, N, G, yeux, base, graine=1):
    """Peau : teinte de base, variations douces, lèvres, ongles, paumes, sourcils froncés."""
    img = np.broadcast_to(base, P.shape).copy()
    img *= (1 + 0.05 * bruit(P, 25, graine))[..., None]
    img *= (1 + 0.025 * bruit(P, 140, graine + 1))[..., None]
    levres, ongles, paumes = (np.nan_to_num(G[..., i]) for i in range(3))
    img = melange(img, base * np.array([0.82, 0.66, 0.66], np.float32), levres * 0.7)
    img = melange(img, np.minimum(base * 1.55, 1), ongles * 0.8)
    img = melange(img, np.minimum(base * np.array([1.32, 1.2, 1.16], np.float32), 1), paumes * 0.7)
    sourcils = np.zeros(P.shape[:2], np.float32)
    devant = np.nan_to_num(N[..., 1]) < -0.25
    for e, cote in yeux:
        dx = (P[..., 0] - e[0]) * cote                 # > 0 vers l'extérieur
        dz = P[..., 2] - e[2]
        h = 0.0165 + 0.004 * (1 - np.clip(dx / 0.024, -1, 1) ** 2) - 0.006 * np.clip(-dx / 0.014, 0, 1)
        ep = 0.0048 * (1 - 0.55 * np.clip(dx / 0.026, 0, 1))
        dans = lisse(-0.016, -0.011, dx) * (1 - lisse(0.022, 0.028, dx))
        m = (1 - lisse(ep * 0.6, ep, np.abs(dz - h))) * dans
        poils = 0.7 + 0.3 * np.sin(dx * 900 + dz * 1500)
        sourcils = np.maximum(sourcils, np.nan_to_num(m * poils) * devant)
    img = melange(img, srgb(28, 18, 14), np.clip(sourcils, 0, 1) * 0.92)
    return img


def tissu(P, base, graine, force=0.06):
    trame = 0.5 * (np.sin(P[..., 0] * 700) * np.sin(P[..., 2] * 700) + np.sin(P[..., 1] * 650) * np.sin(P[..., 2] * 690))
    return base * (1 + force * np.nan_to_num(trame) + 0.05 * bruit(P, 30, graine))[..., None]


def soleil(P, N, centre, or_, fond_img, k=1.0):
    """Soleil levant sur la poitrine : demi-disque, rayons, deux lignes d'horizon (k = taille)."""
    dx = (P[..., 0] - centre[0]) / k; dz = (P[..., 2] - centre[2]) / k
    devant = np.nan_to_num(P[..., 1]) < centre[1]      # moitié avant (la normale de la doublure est inversée)
    r = np.hypot(dx, dz); a = np.arctan2(dz, dx)
    disque = (r < 0.03) & (dz >= -0.001)
    ray = (dz > 0.002) & (r > 0.035) & (r < 0.064)
    f = np.abs(np.mod(a / (np.pi / 11) + 0.5, 1.0) - 0.5)
    ray &= f < 0.24 * (1 - (r - 0.035) / 0.031)
    lignes = ((dz < -0.005) & (dz > -0.0095) & (np.abs(dx) < 0.056)) | \
             ((dz < -0.0145) & (dz > -0.018) & (np.abs(dx) < 0.042))
    m = np.nan_to_num((disque | ray | lignes) & devant).astype(np.float32)
    return melange(fond_img, or_, m)


def chevrons(P, centre_y, base, motif, rayon=0.14):
    s = np.arctan2(P[..., 1] - centre_y, P[..., 0]) * rayon
    u = np.abs(np.mod(s / 0.07, 1.0) - 0.5) * 0.07
    w = np.mod((P[..., 2] + u * 1.2) / 0.05, 1.0)
    m = ((w > 0.28) & (w < 0.46)).astype(np.float32)
    img = melange(np.broadcast_to(base, P.shape).copy(), motif, np.nan_to_num(m))
    fils = np.mod(s / 0.006, 1.0) < 0.25
    return img * np.where(np.nan_to_num(fils)[..., None], 0.86, 1.0)


def losanges(P, centre_y, base, motif, rayon=0.15):
    s = np.arctan2(P[..., 1] - centre_y, P[..., 0]) * rayon
    a = np.abs(np.mod(s / 0.045, 1.0) - 0.5) + np.abs(np.mod(P[..., 2] / 0.045, 1.0) - 0.5)
    m = (((a > 0.2) & (a < 0.27)) | (a < 0.06)).astype(np.float32)
    return melange(np.broadcast_to(base, P.shape).copy(), motif, np.nan_to_num(m))
