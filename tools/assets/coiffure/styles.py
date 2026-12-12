"""Styles de coiffure HD (docs/tech/coiffure.md) : où naissent les mèches et quel chemin elles
suivent. Réglages par héros dans data/personnages/coiffures.json.

- « vanilles » (Kamé adulte, Tidiane) : mèches torsadées courtes, dressées, qui remplissent le
  volume de la coiffure Meshy (même silhouette, même type de coiffure) ;
- « tresses » (Alma adulte) : tresses fines nées sous le bandeau, qui tombent en suivant le
  crâne puis le corps, sans le traverser ;
- « ras » (Sékou) : cheveux blancs ras, petites boucles serrées sur la zone de la coiffure.
Toutes posent d'abord un dessous : la coiffure Meshy rabattue sur le crâne (cheveux ras).
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

from meches import surface_samples, poisson, unit
from tete import Tete, push_out

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "visage"))
from maillage import boundary_vertices, ring_distance  # noqa: E402

UP = np.array([0.0, 1.0, 0.0])
# Échantillons tirés sur la coiffure Meshy pour placer les racines [D].
SAMPLES = 40000
# Bord du dessous : hauteur au bord (m) et anneaux de raccord vers [dessous_m] [D].
BORD_M = 0.0015
BORD_ANNEAUX = 3


def cap(tete: Tete, pos: np.ndarray, nrm: np.ndarray, tri: np.ndarray,
        reglage: dict) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Dessous ras : triangles Meshy de la tête, rabattus à [dessous_m] au-dessus du crâne.
    Rend, par sommet (dédoublés par triangle) : position, normale, direction depuis le centre
    (pour les UV) et indice du sommet Meshy d'origine (pour la peau)."""
    rel = pos - tete.center
    dirs = unit(rel)
    dist = np.linalg.norm(rel, axis=1)
    scalp = tete.scalp(dirs)
    near = (dist - scalp) < float(reglage.get("dessous_max_m", 1.0))
    near &= dist < float(reglage.get("tete_max_m", 0.2))
    near &= dirs[:, 1] > float(reglage.get("dessous_bas", -1.0))
    keep = near[tri].all(axis=1)
    flat = tri[keep].reshape(-1)
    # Hauteur du dessous : [dessous_m] au cœur (une masse sombre sous les boucles, sans vide
    # entre elles), ramenée à 1,5 mm sur trois anneaux au bord (raccord avec le visage).
    lift = np.full(len(pos), float(reglage.get("dessous_m", 0.002)))
    if keep.any():
        sub = tri[keep]
        border = boundary_vertices(sub, len(pos))
        ring = ring_distance(sub, len(pos), border, BORD_ANNEAUX)
        bord = float(reglage.get("dessous_bord_m", BORD_M))  # Kamé : caché sous la coiffure d'un bloc
        lift = bord + (lift - bord) * np.minimum(ring / BORD_ANNEAUX, 1.0) ** 0.7
    new = tete.center + dirs[flat] * (scalp[flat] + lift[flat])[:, None]
    normals = dirs[flat]
    if reglage.get("garder_bas"):
        # Sous [dessous_bas] (tresses Meshy qui tombent sur le col) : gardé tel quel, caché sous
        # les nouvelles tresses ; il bouche les trous que la coiffure Meshy laisse au corps.
        low = (dirs[:, 1] <= float(reglage.get("dessous_bas", -1.0)))[tri].any(axis=1) & ~keep
        flat_low = tri[low].reshape(-1)
        new = np.vstack([new, pos[flat_low]])
        normals = np.vstack([normals, nrm[flat_low]])
        flat = np.concatenate([flat, flat_low])
    return new, normals, dirs[flat], flat


def _roots(tete: Tete, pos: np.ndarray, tri: np.ndarray, spacing: float,
           rng: np.random.Generator, keep_dir=None) -> np.ndarray:
    samples = surface_samples(pos, tri, SAMPLES, rng)
    dirs = unit(samples - tete.center)
    if keep_dir is not None:
        dirs = dirs[keep_dir(dirs)]
    on = tete.on_scalp(dirs)
    return dirs[poisson(on, spacing, rng)]


def vanilles(tete: Tete, pos: np.ndarray, tri: np.ndarray, r: dict,
             rng: np.random.Generator) -> list[tuple[np.ndarray, np.ndarray]]:
    """Mèches torsadées dressées sur le dessus (au-dessus de [zone_haut], sinus de l'élévation
    depuis le centre de la tête) et sur le front ([zone_front], frange courte qui couvre la
    lisière) ; ailleurs, le dessous ras fait le dégradé des tempes."""
    zone = float(r.get("zone_haut", 0.3))
    front = float(r.get("zone_front", 2.0))  # sinus vers l'avant : la frange au ras du front
    dirs = _roots(tete, pos, tri, float(r["ecart_m"]), rng,
                  lambda d: (d[:, 1] > zone) | (d[:, 2] > front))
    scalp = tete.scalp(dirs)
    out = []
    seg = int(r.get("segments", 5))
    for d, s in zip(dirs, scalp):
        rise = np.clip((d[1] - zone) / max(1.0 - zone, 1e-6) * 2.5, 0.0, 1.0)  # 0 : frange courte
        length = float(r["longueur_m"]) * (0.45 + 0.55 * rise) * (1.0 + rng.normal(0, 0.12))
        length = max(length, float(r.get("longueur_min_m", 0.006)))
        dresse = unit(d + UP * float(r.get("dressage", 0.3)) + rng.normal(0, float(r.get("desordre", 0.25)), 3))
        side = unit(np.cross(dresse, rng.normal(0, 1, 3)))
        root = tete.center + d * (s - 0.002)
        k = np.linspace(0.0, 1.0, seg + 1)
        bend = float(r.get("ondulation", 0.08)) * length
        pts = root + dresse * (length * k)[:, None] + side * (bend * np.sin(np.pi * k))[:, None]
        # La pointe retombe un peu (poids de la mèche) [D].
        pts += -UP * (float(r.get("retombe", 0.15)) * length * k ** 2)[:, None]
        # Boucle : la mèche s'enroule en spirale autour de sa ligne (cheveux crépus).
        coil = float(r.get("boucle_m", 0.0))
        if coil > 0:
            other = np.cross(dresse, side)
            turn = 2.0 * np.pi * length * k / float(r.get("boucle_pas_m", 0.01)) + rng.random() * 6.283
            pts += (side[None] * np.cos(turn)[:, None] + other[None] * np.sin(turn)[:, None]) * (coil * np.sqrt(k))[:, None]
        # Profil : renflée au milieu (boucle ronde) puis effilée au bout [D].
        rad = (float(r["rayon_m"]) * (1.0 + rng.normal(0, 0.1))
               * (1.0 + float(r.get("renflement", 0.0)) * np.sin(np.pi * k) ** 0.7)
               * (1.0 - float(r.get("effilage", 0.35)) * k ** 1.5))
        out.append((pts, rad))
    return out


def locks(tete: Tete, pos: np.ndarray, tri: np.ndarray, r: dict,
          rng: np.random.Generator) -> list[tuple[np.ndarray, np.ndarray]]:
    """Locks du dessus : elles poussent là où la coiffure Meshy est épaisse (au-delà de
    [epaisseur_min_m] ; tempes et nuque restent rasées par le dessous), se dressent puis
    retombent vers l'avant ([avant], [cote], [chute], [raideur]) sans jamais passer sous le
    crâne ni le visage."""
    dirs = _roots(tete, pos, tri, float(r["ecart_m"]), rng)
    thick = tete.hull(dirs) - tete.scalp(dirs)
    dirs = dirs[thick > float(r.get("epaisseur_min_m", 0.006))]
    step = float(r.get("pas_m", 0.012))
    gap = float(r.get("ecart_crane_m", 0.004))
    stiff = float(r.get("raideur", 0.8))
    out = []
    for d in dirs:
        length = float(r["longueur_m"]) * (1.0 + rng.normal(0, 0.15))
        length = max(length, float(r.get("longueur_min_m", 0.03)))
        fall = unit(np.array([float(r.get("cote", 0.0)), -float(r.get("chute", 0.6)),
                              float(r.get("avant", 1.0))]) + rng.normal(0, float(r.get("desordre", 0.15)), 3))
        heading = unit(d + UP * float(r.get("dressage", 0.5)))
        p = tete.center + d * (tete.scalp(d[None])[0] - 0.002)
        pts = [p]
        for _ in range(max(int(length / step), 3)):
            heading = unit(heading * stiff + fall * (1.0 - stiff))
            p = p + heading * step
            rel = p - tete.center
            dist = np.linalg.norm(rel)
            floor = tete.scalp(unit(rel)[None])[0] + gap
            if dist < floor:  # jamais sous le crâne ni dans le visage : on ressort
                p = tete.center + rel / dist * floor
            heading = unit(p - pts[-1])
            pts.append(p)
        pts = np.array(pts)
        k = np.linspace(0.0, 1.0, len(pts))
        rad = (float(r["rayon_m"]) * (1.0 + rng.normal(0, 0.1))
               * (1.0 - float(r.get("effilage", 0.2)) * k ** 2))
        out.append((pts, rad))
    return out


def tresses(tete: Tete, pos: np.ndarray, tri: np.ndarray, r: dict, rng: np.random.Generator,
            body_pos: np.ndarray, body_nrm: np.ndarray) -> list[tuple[np.ndarray, np.ndarray]]:
    """Tresses fines qui tombent sur le crâne puis sur le corps (sans le traverser)."""
    front = float(r.get("visage_libre_cos", 0.8))
    low = float(r.get("racine_bas", -0.15))
    forward = np.array([0.0, 0.0, 1.0])

    def keep(d: np.ndarray) -> np.ndarray:
        flat = unit(d * np.array([1.0, 0.0, 1.0]))
        return (d[:, 1] > low) & ((flat @ forward) < front)

    dirs = _roots(tete, pos, tri, float(r["ecart_m"]), rng, keep)
    step = float(r.get("pas_m", 0.016))
    gap = float(r.get("ecart_corps_m", 0.006))
    out = []
    for d in dirs:
        length = float(r["longueur_m"]) * (1.0 + rng.normal(0, 0.08))
        count = max(int(length / step), 3)
        p = tete.center + d * (tete.scalp(d[None])[0] - 0.002)
        # Départ : la pente du crâne vers le bas (vers l'arrière au sommet de la tête).
        down = -UP - d * np.dot(-UP, d)
        if np.linalg.norm(down) < 0.3:
            down = down + np.array([0.0, 0.0, -0.5]) - d * np.dot(np.array([0.0, 0.0, -0.5]), d)
        heading = unit(down)
        stiff = float(r.get("raideur", 0.75))
        pts = [p]
        for _ in range(count):
            heading = unit(heading * stiff - UP * (1.0 - stiff))
            p = p + heading * step
            # Jamais sous le crâne ni dans le corps : on ressort, puis on repart de là.
            rel = p - tete.center
            dist = np.linalg.norm(rel)
            floor = tete.scalp(unit(rel)[None])[0] + gap
            if dist < floor:
                p = tete.center + rel / dist * floor
            p = push_out(p[None], body_pos, body_nrm, gap)[0]
            heading = unit(p - pts[-1])
            pts.append(p)
        pts = np.array(pts)
        k = np.linspace(0.0, 1.0, len(pts))
        rad = float(r["rayon_m"]) * (1.0 + rng.normal(0, 0.08)) * (1.0 - 0.3 * k ** 3)
        out.append((pts, rad))
    return out


def ras(tete: Tete, pos: np.ndarray, tri: np.ndarray, r: dict,
        rng: np.random.Generator) -> list[tuple[np.ndarray, np.ndarray]]:
    """Petites boucles ras, couchées vers l'arrière."""
    dirs = _roots(tete, pos, tri, float(r["ecart_m"]), rng)
    out = []
    for d in dirs:
        root = tete.on_scalp(d[None], -0.001)[0]
        length = float(r["longueur_m"]) * (0.7 + 0.6 * rng.random())
        back = unit(np.cross(d, np.cross(np.array([0.0, 0.0, -1.0]), d)) + 1e-6)
        head = unit(d * 0.35 + back * 0.65 + rng.normal(0, 0.25, 3))
        k = np.linspace(0.0, 1.0, int(r.get("segments", 2)) + 1)
        pts = root + head * (length * k)[:, None]
        rad = float(r["rayon_m"]) * (1.0 - 0.3 * k)
        out.append((pts, rad))
    return out
