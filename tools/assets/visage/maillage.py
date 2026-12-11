"""Géométrie du visage détaché (lot B3, docs/tech/visage.md) : choix des triangles de la tête,
subdivision courbe (tessellation de Phong) et nouvelle carte UV de la tête.

Tout est pur numpy et déterministe : deux appels sur le même GLB rendent la même tête (les
vues à repeindre et la cuisson qui les recolle tombent pixel pour pixel).
"""
from __future__ import annotations

import numpy as np

# Os dont les triangles forment le visage détaché (squelette Mixamo).
HEAD_BONES = ("Head", "HeadTop_End", "Neck")
# Force de la tessellation de Phong (0 : milieux droits, 1 : plans tangents) [D].
PHONG = 0.6
# Part de la hauteur de la carte UV donnée au haut de la tête (au-dessus du centre) [D].
PART_HAUT = 0.55


def head_joints(joint_names: list[str]) -> list[int]:
    return [i for i, n in enumerate(joint_names) if any(n.endswith(b) for b in HEAD_BONES)]


def head_triangles(tri: np.ndarray, joints: np.ndarray, weights: np.ndarray,
                   wanted: list[int]) -> np.ndarray:
    """Triangles dont les trois sommets suivent surtout la tête ou le cou."""
    dominant = joints[np.arange(len(joints)), weights.argmax(axis=1)]
    on_head = np.isin(dominant, wanted)
    return on_head[tri].all(axis=1)


def _edges(tri: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Arêtes uniques (a < b) et, pour chaque triangle, l'indice de ses trois arêtes."""
    e = np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]])
    e.sort(axis=1)
    uniq, inv = np.unique(e, axis=0, return_inverse=True)
    return uniq, inv.reshape(3, -1).T


def boundary_vertices(tri: np.ndarray, n_vertices: int) -> np.ndarray:
    """Sommets posés sur le bord du morceau (arêtes portées par un seul triangle)."""
    e = np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]])
    e.sort(axis=1)
    uniq, count = np.unique(e, axis=0, return_counts=True)
    out = np.zeros(n_vertices, dtype=bool)
    out[uniq[count == 1].reshape(-1)] = True
    return out


def ring_distance(tri: np.ndarray, n_vertices: int, seeds: np.ndarray, rings: int) -> np.ndarray:
    """Nombre d'anneaux d'arêtes entre chaque sommet et les graines (plafonné à [rings])."""
    dist = np.full(n_vertices, rings, dtype=np.int64)
    dist[seeds] = 0
    edges, _ = _edges(tri)
    for step in range(1, rings):
        near = dist[edges] == step - 1
        touched = np.concatenate([edges[near[:, 0], 1], edges[near[:, 1], 0]])
        fresh = touched[dist[touched] > step]
        dist[fresh] = step
    return dist


def subdivide(pos: np.ndarray, nrm: np.ndarray, attrs: dict[str, np.ndarray], tri: np.ndarray,
              locked: np.ndarray, corners: np.ndarray
              ) -> tuple[np.ndarray, np.ndarray, dict, np.ndarray, np.ndarray, np.ndarray]:
    """Un niveau de subdivision 1 → 4. Le milieu d'une arête intérieure suit la tessellation de
    Phong (silhouette arrondie, traits gardés) ; celui d'une arête de bord reste droit, pour ne
    pas ouvrir de fente avec le corps. [attrs] : attributs par sommet moyennés (poids denses…) ;
    [corners] (n, 3, c) : attributs par coin de triangle (UV d'origine, coutures comprises)."""
    edges, tri_edges = _edges(tri)
    a, b = edges[:, 0], edges[:, 1]
    mid = (pos[a] + pos[b]) / 2

    def project(p: np.ndarray, q: np.ndarray, n: np.ndarray) -> np.ndarray:
        return p - ((p - q) * n).sum(axis=1, keepdims=True) * n

    curved = (project(mid, pos[a], nrm[a]) + project(mid, pos[b], nrm[b])) / 2
    edge_locked = locked[a] & locked[b]
    mid = np.where(edge_locked[:, None], mid, mid + PHONG * (curved - mid))
    n_mid = nrm[a] + nrm[b]
    n_mid /= np.maximum(np.linalg.norm(n_mid, axis=1, keepdims=True), 1e-9)
    base = len(pos)
    new_pos = np.concatenate([pos, mid])
    new_nrm = np.concatenate([nrm, n_mid])
    new_attrs = {k: np.concatenate([v, (v[a] + v[b]) / 2]) for k, v in attrs.items()}
    new_locked = np.concatenate([locked, edge_locked])
    m = tri_edges + base  # milieux de (0,1), (1,2), (2,0)
    v0, v1, v2 = tri[:, 0], tri[:, 1], tri[:, 2]
    new_tri = np.concatenate([
        np.stack([v0, m[:, 0], m[:, 2]], 1), np.stack([m[:, 0], v1, m[:, 1]], 1),
        np.stack([m[:, 2], m[:, 1], v2], 1), np.stack([m[:, 0], m[:, 1], m[:, 2]], 1)])
    c0, c1, c2 = corners[:, 0], corners[:, 1], corners[:, 2]
    c01, c12, c20 = (c0 + c1) / 2, (c1 + c2) / 2, (c2 + c0) / 2
    new_corners = np.concatenate([
        np.stack([c0, c01, c20], 1), np.stack([c01, c1, c12], 1),
        np.stack([c20, c12, c2], 1), np.stack([c01, c12, c20], 1)])
    return new_pos, new_nrm, new_attrs, new_tri, new_locked, new_corners


def head_frame(pos: np.ndarray, head_pos: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Centre de la tête (milieu de la boîte des sommets de l'os de la tête) et face (+z)."""
    lo, hi = head_pos.min(axis=0), head_pos.max(axis=0)
    center = (lo + hi) / 2
    center[1] = lo[1] + 0.45 * (hi[1] - lo[1])
    return center, np.array([0.0, 0.0, 1.0])


def weld(pos: np.ndarray, tri: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Sommets confondus soudés (coutures de la texture d'origine) : rend (premier sommet de
    chaque groupe, triangles réindexés sur les groupes)."""
    _, first, inv = np.unique(np.round(pos, 5), axis=0, return_index=True, return_inverse=True)
    return first, inv.reshape(-1)[tri]


def head_uv(pos: np.ndarray, tri: np.ndarray, center: np.ndarray
            ) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Carte UV de la tête : longitude (face au milieu, couture derrière) ; en hauteur,
    l'élévation vue du centre au-dessus de lui (le crâne), la hauteur en dessous (le cou). Les triangles qui chevauchent la couture reçoivent leurs propres sommets, décalés
    d'un tour (u > 1) : la texture se répète (repeat_enable dans le matériau). Rend (uv par
    sommet, triangles réindexés, sommets d'origine des doublons ajoutés en fin)."""
    d = pos - center
    lon = np.arctan2(d[:, 0], d[:, 2])  # 0 = face
    elev = np.arctan2(d[:, 1], np.hypot(d[:, 0], d[:, 2]))
    u = 0.5 + lon / (2 * np.pi)
    low = max(float(-d[:, 1].min()), 1e-6)
    v = np.where(d[:, 1] >= 0, PART_HAUT * (1 - elev / (np.pi / 2)),
                 PART_HAUT + (1 - PART_HAUT) * (-d[:, 1] / low))
    uv = np.stack([u, np.clip(v, 0.0, 1.0)], axis=1)
    tri = tri.copy()
    span = uv[tri, 0].max(axis=1) - uv[tri, 0].min(axis=1)
    extra: list[int] = []
    for t in np.flatnonzero(span > 0.5):
        for k in range(3):
            if uv[tri[t, k], 0] < 0.5:
                extra.append(tri[t, k])
                tri[t, k] = len(uv) + len(extra) - 1
    if extra:
        shifted = uv[extra].copy()
        shifted[:, 0] += 1.0
        uv = np.concatenate([uv, shifted])
    return uv.astype(np.float32), tri, np.array(extra, dtype=np.int64)
