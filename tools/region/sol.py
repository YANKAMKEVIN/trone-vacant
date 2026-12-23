"""Carte du sol d'une région : où l'on passe, où l'on cultive, où coule le sable, où tombe l'ombre.

Une image de 1200 points de côté (un point pour 25 cm), lue par `region_ground.gdshader` et par
[RegionGrass] : rouge = usure (l'herbe a cédé), vert = champ, bleu = sable, alpha = lumière (255) ou
ombre au pied des bâtiments, des arbres et des rochers."""
import math

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates

SIDE = 1200


class Soil:
    def __init__(self, size):
        self.size, self.cell = size, size / SIDE
        self.X, self.Z = np.meshgrid((np.arange(SIDE) + .5) * self.cell - size / 2, (np.arange(SIDE) + .5) * self.cell - size / 2)
        self.worn, self.field, self.sand, self.light = (np.zeros((SIDE, SIDE)) for _ in range(4))
        self.light += 1
        rng = np.random.default_rng(3)
        a, b = gaussian_filter(rng.standard_normal((SIDE, SIDE)), 9), gaussian_filter(rng.standard_normal((SIDE, SIDE)), 2.2)
        self.rough = a / a.std() * .6 + b / b.std() * .4

    def window(self, x, z, r):
        i0, i1 = [int(np.clip((x + s * r + self.size / 2) / self.cell, 0, SIDE)) for s in (-1, 1)]
        j0, j1 = [int(np.clip((z + s * r + self.size / 2) / self.cell, 0, SIDE)) for s in (-1, 1)]
        return np.s_[j0:j1 + 1, i0:i1 + 1]

    def track(self, points, width, wear=1.0, ruts=False):
        """Chemin : pleine usure au milieu, bords mangés ; `ruts` : deux ornières et une bande d'herbe entre elles."""
        dist, side = np.full((SIDE, SIDE), 1e3), np.zeros((SIDE, SIDE))
        for (x0, z0), (x1, z1) in zip(points, points[1:]):
            long = math.hypot(x1 - x0, z1 - z0)
            if long < 1e-6:
                continue
            s = self.window((x0 + x1) / 2, (z0 + z1) / 2, long / 2 + width + 3)
            ux, uz = (x1 - x0) / long, (z1 - z0) / long
            px, pz = self.X[s] - x0, self.Z[s] - z0
            t = np.clip(px * ux + pz * uz, 0, long)
            d = np.hypot(px - t * ux, pz - t * uz)
            near = d < dist[s]
            dist[s] = np.where(near, d, dist[s])
            side[s] = np.where(near, px * uz - pz * ux, side[s])
        half = width / 2 * (1 + .22 * self.rough)
        w = np.clip(1.15 - (dist / np.maximum(half, .1)) ** 2 * .75, 0, 1) * wear
        if ruts:
            groove = np.exp(-((np.abs(side) - .72) / .20) ** 2) * (dist < 1.4)
            crest = np.exp(-(side / .30) ** 2) * (dist < .8)
            w = w * (1 - .55 * crest * np.clip(.7 + .5 * self.rough, 0, 1))
            self.light *= 1 - .22 * groove * (w > .4)
        self.worn = np.maximum(self.worn, w)

    def yard(self, x, z, r, wear=1.0):
        """Aire battue : une place, un seuil, le tour d'un puits."""
        s = self.window(x, z, r * 1.6)
        d = np.hypot(self.X[s] - x, self.Z[s] - z) / (r * (1 + .16 * self.rough[s]))
        self.worn[s] = np.maximum(self.worn[s], np.clip((1.25 - d) * 1.9, 0, 1) * wear)

    def crop(self, x0, x1, z0, z1):
        edge = np.minimum(np.minimum(self.X - x0, x1 - self.X), np.minimum(self.Z - z0, z1 - self.Z)) + .5 * self.rough
        self.field = np.maximum(self.field, np.clip(edge * .9, 0, 1))

    def shade(self, x, z, w, d, yaw, depth=.55, soft=1.1, round_=True):
        """Ombre de contact d'une pièce de w × d mètres."""
        s = self.window(x, z, max(w, d) / 2 + soft * 3)
        a = math.radians(yaw)
        px, pz = self.X[s] - x, self.Z[s] - z
        u, v = px * math.cos(a) - pz * math.sin(a), px * math.sin(a) + pz * math.cos(a)
        if round_:
            out = (np.hypot(u / (w / 2), v / (d / 2)) - 1) * min(w, d) / 2
        else:
            out = np.hypot(np.maximum(np.abs(u) - w / 2, 0), np.maximum(np.abs(v) - d / 2, 0))
        self.light[s] = np.minimum(self.light[s], 1 - depth * np.exp(-np.maximum(out, 0) / soft))

    def hollows(self, h, pace):
        """Le fond des creux et le pied des falaises reçoivent moins de ciel."""
        lift = gaussian_filter(h, 5) - h
        coarse = np.clip(1 - .11 * np.maximum(lift, 0), .6, 1)
        g = np.stack([(self.Z + self.size / 2) / pace, (self.X + self.size / 2) / pace])
        self.light *= map_coordinates(coarse, g, order=1, mode="nearest")

    def save(self, path):
        full = [np.clip(a, 0, 1) for a in (self.worn, self.field * (1 - self.worn), self.sand * (1 - self.worn), self.light)]
        Image.fromarray((np.stack(full, 2) * 255).round().astype("u1"), "RGBA").save(path)
