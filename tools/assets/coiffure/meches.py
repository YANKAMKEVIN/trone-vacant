"""Géométrie des coiffures HD (lot B3 suite, docs/tech/coiffure.md) : mèches en tubes, numpy seul.

Une mèche est une ligne de points (racine sur le crâne, pointe au bout) ; [tube] l'habille d'un
tube fermé dont la section tourne le long de la mèche : deux torons enroulés pour une vanille,
trois pour une tresse (bosses de la section qui suivent une hélice), un rond simple sinon. La
coordonnée u fait le tour du tube, v suit la longueur (en mètres × [V_PAR_METRE]) : la texture
des mèches (texture.py) se répète dans les deux sens.
"""
from __future__ import annotations

import numpy as np

# Tuiles de texture par mètre de mèche, par défaut [D] (une torsade de toron par tuile).
V_PAR_METRE = 40.0


def unit(v: np.ndarray) -> np.ndarray:
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)


def frames(points: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Repères transportés le long de la ligne (tangente, normale, binormale), sans vrille."""
    n = len(points)
    tangent = np.zeros_like(points)
    tangent[1:-1] = points[2:] - points[:-2]
    tangent[0] = points[1] - points[0]
    tangent[-1] = points[-1] - points[-2]
    tangent = unit(tangent)
    ref = np.array([0.0, 1.0, 0.0]) if abs(tangent[0][1]) < 0.9 else np.array([1.0, 0.0, 0.0])
    normal = np.zeros_like(points)
    normal[0] = unit(np.cross(tangent[0], ref))
    for i in range(1, n):
        # Transport parallèle : la normale précédente, redressée sur le nouveau plan.
        m = normal[i - 1] - tangent[i] * np.dot(normal[i - 1], tangent[i])
        normal[i] = unit(m) if np.linalg.norm(m) > 1e-9 else normal[i - 1]
    binormal = np.cross(tangent, normal)
    return tangent, normal, binormal


def arc_length(points: np.ndarray) -> np.ndarray:
    seg = np.linalg.norm(np.diff(points, axis=0), axis=1)
    return np.concatenate([[0.0], np.cumsum(seg)])


def tube(points: np.ndarray, radius: np.ndarray, sides: int, torons: int = 0,
         relief: float = 0.0, phase: float = 0.0, v_par_metre: float = V_PAR_METRE) -> dict:
    """Tube fermé autour de [points] (rayon par point). [torons] bosses (relief : part du rayon)
    suivent une hélice qui fait un tour de toron par tuile de texture (pas = torons / v_par_metre,
    la même que texture.meches) ; la pointe se ferme sur un sommet. Rend positions, normales,
    uv, triangles et l'indice du point de la ligne de chaque sommet (pour la peau)."""
    count = len(points)
    tangent, normal, binormal = frames(points)
    s = arc_length(points)
    theta = np.linspace(0.0, 2.0 * np.pi, sides + 1)  # couture dédoublée en u = 1
    pas = max(torons, 1) / v_par_metre
    twist = phase + 2.0 * np.pi * s / pas
    ang = theta[None, :] + 0.0 * s[:, None]
    bump = 1.0 + relief * np.cos(torons * (ang - twist[:, None])) if torons else np.ones_like(ang)
    r = radius[:, None] * bump
    ca, sa = np.cos(ang)[..., None], np.sin(ang)[..., None]
    offset = ca * normal[:, None, :] + sa * binormal[:, None, :]
    pos = points[:, None, :] + offset * r[..., None]
    nrm = offset - tangent[:, None, :] * 0.15  # légèrement penchées vers la racine
    uv = np.stack([np.broadcast_to(theta / (2.0 * np.pi), ang.shape),
                   np.broadcast_to((s * v_par_metre)[:, None], ang.shape)], axis=-1)
    ring = np.broadcast_to(np.arange(count)[:, None], ang.shape)
    pos, nrm, uv, ring = (a.reshape(-1, a.shape[-1]) if a.ndim == 3 else a.reshape(-1)
                          for a in (pos, nrm, uv, ring))
    width = sides + 1
    tri = []
    for i in range(count - 1):
        for j in range(sides):
            a, b = i * width + j, i * width + j + 1
            c, d = a + width, b + width
            tri += [(a, b, c), (b, d, c)]  # faces tournées vers l'extérieur
    # Pointe : un sommet au bout, un éventail sur le dernier anneau.
    tip = len(pos)
    pos = np.vstack([pos, points[-1] + tangent[-1] * radius[-1] * 0.8])
    nrm = np.vstack([nrm, tangent[-1]])
    uv = np.vstack([uv, [0.5, s[-1] * v_par_metre + 0.1]])
    ring = np.concatenate([ring, [count - 1]])
    last = (count - 1) * width
    tri += [(last + j, last + j + 1, tip) for j in range(sides)]
    return {"pos": pos, "nrm": unit(nrm), "uv": uv.astype(np.float32),
            "tri": np.array(tri, dtype=np.int64), "ring": ring.astype(np.int64)}


def merge(parts: list[dict]) -> dict:
    """Réunit des morceaux ({pos, nrm, uv, tri, ...}) en un seul maillage."""
    out: dict = {k: [] for k in parts[0]}
    base = 0
    for p in parts:
        for k, v in p.items():
            out[k].append(v + base if k == "tri" else v)
        base += len(p["pos"])
    return {k: np.concatenate(v) for k, v in out.items()}


def poisson(points: np.ndarray, spacing: float, rng: np.random.Generator) -> np.ndarray:
    """Indices d'un sous-ensemble de [points] espacés d'au moins [spacing] (tirage par grille)."""
    order = rng.permutation(len(points))
    cell = spacing / np.sqrt(3.0)
    grid: dict[tuple[int, int, int], list[int]] = {}
    kept: list[int] = []
    for i in order:
        p = points[i]
        key = tuple((p // cell).astype(int))
        ok = True
        for dx in (-2, -1, 0, 1, 2):
            for dy in (-2, -1, 0, 1, 2):
                for dz in (-2, -1, 0, 1, 2):
                    for j in grid.get((key[0] + dx, key[1] + dy, key[2] + dz), ()):
                        if np.sum((points[j] - p) ** 2) < spacing * spacing:
                            ok = False
                            break
                    if not ok:
                        break
                if not ok:
                    break
            if not ok:
                break
        if ok:
            grid.setdefault(key, []).append(int(i))
            kept.append(int(i))
    return np.array(sorted(kept), dtype=np.int64)


def surface_samples(pos: np.ndarray, tri: np.ndarray, count: int,
                    rng: np.random.Generator) -> np.ndarray:
    """[count] points tirés sur la surface (au prorata de l'aire des triangles)."""
    a, b, c = pos[tri[:, 0]], pos[tri[:, 1]], pos[tri[:, 2]]
    area = 0.5 * np.linalg.norm(np.cross(b - a, c - a), axis=1)
    if area.sum() <= 0:
        return np.zeros((0, 3))
    pick = rng.choice(len(tri), size=count, p=area / area.sum())
    u, v = rng.random(count), rng.random(count)
    flip = u + v > 1
    u[flip], v[flip] = 1 - u[flip], 1 - v[flip]
    return a[pick] + (b[pick] - a[pick]) * u[:, None] + (c[pick] - a[pick]) * v[:, None]
