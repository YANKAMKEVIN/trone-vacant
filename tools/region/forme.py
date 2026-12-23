"""Formes de base du relief d'une région : grille d'un mètre, bruit, courbes et distances aux chemins."""
import numpy as np

SIZE, N = 300, 301
X, Z = np.meshgrid(np.arange(N) - SIZE / 2, np.arange(N) - SIZE / 2)


def step(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def noise(scale, seed):
    rng = np.random.default_rng(seed)
    g = rng.uniform(-1, 1, (int(SIZE / scale) + 4,) * 2)
    u, v = (X + SIZE / 2) / scale, (Z + SIZE / 2) / scale
    i, j = u.astype(int), v.astype(int)
    fu, fv = u - i, v - j
    fu, fv = fu * fu * (3 - 2 * fu), fv * fv * (3 - 2 * fv)
    return (g[j, i] * (1 - fu) + g[j, i + 1] * fu) * (1 - fv) + (g[j + 1, i] * (1 - fu) + g[j + 1, i + 1] * fu) * fv


def curve(points, pace=0.5):
    """Courbe douce par les points (x, z, y), tous les demi-mètres."""
    p = np.array([list(q) for q in points], float)
    p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    out = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        n = max(2, int(np.hypot(*(c - b)[:2]) / pace))
        for t in np.arange(n) / n:
            out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(p[-2])
    return np.array(out)


def near(path):
    """Distance de chaque case au chemin, et hauteur du chemin au point le plus proche."""
    dist, high = np.full(X.shape, 1e9), np.zeros(X.shape)
    for x, z, y in path[::2]:
        i0, i1 = int(max(0, x + 150 - 16)), int(min(N, x + 150 + 17))
        j0, j1 = int(max(0, z + 150 - 16)), int(min(N, z + 150 + 17))
        s = np.s_[j0:j1, i0:i1]
        d = np.hypot(X[s] - x, Z[s] - z)
        m = d < dist[s]
        dist[s] = np.where(m, d, dist[s])
        high[s] = np.where(m, y, high[s])
    return dist, high
