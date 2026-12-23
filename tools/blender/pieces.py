"""Formes de base du kit d'Ekondo (Blender) : tubes, tours, pétales de chaume, matières.

Chaque fonction rend un objet Blender. Unités : mètres, Z vers le haut."""
import math
import random

import bpy
from mathutils import Vector

TAU = math.tau
# Finesse des formes : « film » pour les images, « haut » (S24) et « leger » (S21) pour le jeu, « loin »
# pour une pièce vue à plus de 50 m (les tubes plus minces que `mince` disparaissent).
# ecart : tolérance de simplification des courbes (m) ; tour : pans d'une forme ronde ; bord : chanfreins.
FINESSES = {
    "film": {"ecart": 0.0, "tour": 1.0, "tube": 4, "bord": True, "petale": (14, 44), "verre": (8, 30), "bille": (20, 12), "brins": 1.0, "largeur": 1.0, "plein": True},
    "haut": {"ecart": 0.007, "tour": 0.42, "tube": 1, "bord": False, "petale": (8, 16), "verre": (4, 10), "bille": (8, 6), "brins": 0.17, "largeur": 2.6, "plein": True},
    "leger": {"ecart": 0.035, "tour": 0.2, "tube": 0, "bord": False, "petale": (4, 8), "verre": (2, 6), "bille": (5, 4), "brins": 0.0, "largeur": 1.0, "plein": False},
    "loin": {"ecart": 0.12, "tour": 0.1, "tube": 0, "bord": False, "petale": (2, 4), "verre": (1, 2), "bille": (4, 3), "brins": 0.0, "largeur": 1.0, "plein": False, "mince": 0.04},
}
F = dict(FINESSES["film"])


def finesse(name):
    F.clear()
    F.update(FINESSES[name])


def simplify(path, gap):
    """Garde les points utiles d'une courbe (Douglas-Peucker)."""
    if gap <= 0 or len(path) < 3:
        return list(path)
    a, b = path[0], path[-1]
    line = b - a
    far, best = 0, -1.0
    for i in range(1, len(path) - 1):
        d = path[i] - a
        away = (d - line * (d.dot(line) / line.length_squared)).length if line.length_squared > 1e-12 else d.length
        if away > best:
            far, best = i, away
    if best <= gap:
        return [a, b]
    return simplify(path[:far + 1], gap)[:-1] + simplify(path[far:], gap)


def polar(a, r, z=0.0):
    return Vector((math.cos(a) * r, math.sin(a) * r, z))


def mesh(name, verts, faces, mat, smooth=True, uvs=None):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    if uvs:
        layer = me.uv_layers.new(name="UV")
        for loop in me.loops:
            layer.data[loop.index].uv = uvs[loop.vertex_index]
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    if smooth:
        me.shade_smooth()
    return ob


def modifier(ob, kind, **values):
    if kind == "SOLIDIFY" and not F["plein"]:
        return None  # le jeu dessine les deux faces ([KitWind])
    if kind in ("BEVEL", "SUBSURF") and not F["bord"]:
        return None
    m = ob.modifiers.new(kind, kind)
    for key, value in values.items():
        setattr(m, key, value)
    return m


def tube(name, paths, radius, mat, closed=False, res=3):
    """Tubes ronds le long de chemins (listes de points), en un seul objet."""
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = radius
    cu.bevel_resolution = min(res, F["tube"]) if radius > 0.02 else min(res, F["tube"] // 2)
    cu.use_fill_caps = True
    for path in paths:
        path = [Vector(p) for p in path]
        path = simplify(path + [path[0]], F["ecart"])[:-1] if closed else simplify(path, F["ecart"])
        sp = cu.splines.new("POLY")
        sp.points.add(len(path) - 1)
        for i, p in enumerate(path):
            sp.points[i].co = (*p, 1.0)
        sp.use_cyclic_u = closed
    cu.materials.append(mat)
    ob = bpy.data.objects.new(name, cu)
    bpy.context.collection.objects.link(ob)
    return ob


def lathe(name, profile, mat, seg=96, gap=None):
    """Forme de révolution ; `profile` = [(rayon, hauteur)], `gap` = (angle, demi-ouverture)."""
    seg = max(8, round(seg * F["tour"]))
    if F["ecart"] and len(set(profile)) == len(profile):
        profile = [(v.x, v.z) for v in simplify([Vector((r, 0, z)) for r, z in profile], F["ecart"])]
    if gap:
        start, span, cols = gap[0] + gap[1], TAU - 2 * gap[1], seg + 1
    else:
        start, span, cols = 0.0, TAU, seg
    verts = [polar(start + span * i / seg, r, z) for r, z in profile for i in range(cols)]
    faces = []
    for k in range(len(profile) - 1):
        for i in range(seg):
            j = i + 1 if gap else (i + 1) % seg
            faces.append((k * cols + i, k * cols + j, (k + 1) * cols + j, (k + 1) * cols + i))
    return mesh(name, verts, faces, mat)


def smooth_path(points, n):
    """Courbe douce (Catmull-Rom) passant par `points`, en n + 1 points."""
    pts = [Vector(p) for p in points]
    pts = [pts[0] * 2 - pts[1]] + pts + [pts[-1] * 2 - pts[-2]]
    out = []
    for i in range(n + 1):
        t = i / n * (len(pts) - 3)
        k = min(int(t), len(pts) - 4)
        t -= k
        a, b, c, d = pts[k:k + 4]
        out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2
                          + (3 * b - a - 3 * c + d) * t ** 3))
    return out


class Petal:
    """Pétale de toit : `profile` (rayon, hauteur) de l'avant-toit à la pointe, autour de `angle`."""

    def __init__(self, angle, half, profile, taper=0.62, sag=0.05):
        self.angle, self.half, self.taper, self.sag = angle, half, taper, sag
        self.line = smooth_path([(r, 0, z) for r, z in profile], 60)

    def at(self, u, v, lift=0.0):
        x = min(max(v, 0.0), 1.0) * 60
        k = min(int(x), 59)
        p = self.line[k].lerp(self.line[k + 1], x - k)
        t = (self.line[k + 1] - self.line[k]).normalized()
        wide = self.half
        if v > self.taper:
            w = (v - self.taper) / (1 - self.taper)
            wide *= math.sqrt(max(0.0, 1 - w ** 1.8))
        # Le bord retombe : le pétale est bombé, comme une feuille.
        edge = self.sag * (1 - u * u) + 0.10 * (1 - v) * (1 - abs(u)) - 0.05
        r = p.x + (-t.z) * -1 * (edge + lift) * 1.0
        z = p.z + t.x * -1 * (edge + lift)
        # Largeur constante en mètres vers la pointe (le rayon y est petit).
        ref = max(p.x, 1e-3)
        a = self.angle + u * wide * (1.0 if v < self.taper else self.line[int(self.taper * 60)].x / ref)
        return polar(a, r, z)


def petal_shell(name, petal, mat, thick=0.09):
    nu, nv = F["petale"]
    verts, uvs, faces = [], [], []
    for j in range(nv + 1):
        for i in range(nu + 1):
            u = i / nu * 2 - 1
            verts.append(petal.at(u, j / nv * 0.995))
            uvs.append((u * 0.5 + 0.5, j / nv))
    for j in range(nv):
        for i in range(nu):
            a = j * (nu + 1) + i
            faces.append((a, a + 1, a + nu + 2, a + nu + 1))
    ob = mesh(name, verts, faces, mat, uvs=uvs)
    modifier(ob, "SOLIDIFY", thickness=thick, offset=-1.0)
    return ob


def straw(name, petals, count, mats, rng, reach=0.17):
    """Brins de chaume couchés sur les pétales, en rangs qui se recouvrent."""
    count = round(count * F["brins"])
    groups = [([], []) for _ in mats]
    for petal in petals:
        for _ in range(count):
            row = rng.randrange(13)
            v = min(0.93, row / 13 + rng.uniform(-0.012, 0.02))
            u = rng.uniform(-0.985, 0.985)
            verts, faces = groups[rng.randrange(len(mats))]
            size = rng.uniform(0.007, 0.014) * F["largeur"]
            drift = rng.gauss(0, 0.035)
            base = len(verts)
            for k in range(3):
                s = k / 2
                vv = v + reach * s * rng.uniform(0.9, 1.0) - 0.03
                lift = 0.075 * (1 - s) + rng.uniform(0.0, 0.03)
                uu = max(-1, min(1, u + drift * (1 - s)))
                p = petal.at(uu, max(vv, -0.0), lift)
                if vv < 0:  # frange qui dépasse de l'avant-toit
                    p += Vector((p.x, p.y, 0)).normalized() * -vv * 2.2 + Vector((0, 0, vv * 3.2))
                side = Vector((-math.sin(petal.angle), math.cos(petal.angle), 0)) * size
                verts += [p - side, p + side]
            faces += [(base, base + 1, base + 3, base + 2), (base + 2, base + 3, base + 5, base + 4)]
    return [mesh(f"{name}_{i}", v, f, mats[i], smooth=False) for i, (v, f) in enumerate(groups)]


# --- matières ---------------------------------------------------------------------------------

def _nodes(name):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    return mat, nt, nt.nodes["Principled BSDF"]


def _rgb(hexa):
    c = [int(hexa[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return (*[x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c], 1)


def painted(name, dark, light, rough=0.9, scale=3.0, bump=0.35, fine=38.0, metal=0.0, stretch=(1, 1, 1)):
    """Matière peinte à la main : deux tons mêlés en larges touches, relief fin par-dessus."""
    mat, nt, bsdf = _nodes(name)
    mat["sombre"], mat["clair"], mat["metal"] = dark, light, metal
    n, link = nt.nodes, nt.links.new
    co = n.new("ShaderNodeTexCoord")
    mp = n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = stretch
    link(co.outputs["Object"], mp.inputs["Vector"])
    big = n.new("ShaderNodeTexNoise")
    big.inputs["Scale"].default_value = scale
    big.inputs["Detail"].default_value = 5
    big.inputs["Distortion"].default_value = 0.8
    ramp = n.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[1].position = 0.33, 0.68
    ramp.color_ramp.elements[0].color, ramp.color_ramp.elements[1].color = _rgb(dark), _rgb(light)
    small = n.new("ShaderNodeTexNoise")
    small.inputs["Scale"].default_value = fine
    small.inputs["Detail"].default_value = 6
    bp = n.new("ShaderNodeBump")
    bp.inputs["Strength"].default_value = bump
    bp.inputs["Distance"].default_value = 0.02
    for t in (big, small):
        link(mp.outputs["Vector"], t.inputs["Vector"])
    link(big.outputs["Fac"] if "Fac" in big.outputs else big.outputs[0], ramp.inputs["Fac"])
    link(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    link(small.outputs[0], bp.inputs["Height"])
    link(bp.outputs["Normal"], bsdf.inputs["Normal"])
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    return mat


def glow(name, color, strength):
    mat, _, bsdf = _nodes(name)
    mat["sombre"], mat["clair"], mat["lueur"] = color, color, 1.0
    bsdf.inputs["Base Color"].default_value = _rgb(color)
    bsdf.inputs["Emission Color"].default_value = _rgb(color)
    bsdf.inputs["Emission Strength"].default_value = strength
    bsdf.inputs["Roughness"].default_value = 0.2
    return mat


def glass(name, color, inner, strength, shine=.4):
    """Verre de cristal teinté, éclairé du dedans (opaque dans le jeu, sans réfraction coûteuse)."""
    mat, _, bsdf = _nodes(name)
    mat["sombre"], mat["clair"], mat["lueur"] = inner, color, shine
    bsdf.inputs["Base Color"].default_value = _rgb(color)
    bsdf.inputs["Emission Color"].default_value = _rgb(inner)
    bsdf.inputs["Emission Strength"].default_value = strength
    bsdf.inputs["Roughness"].default_value = 0.12
    bsdf.inputs["Alpha"].default_value = 0.72
    return mat


def palette():
    return {
        "terre": painted("terre", "a5694a", "d3a077", 0.92, 1.6, 0.45, 30),
        "argile": painted("argile", "6e2f22", "93452f", 0.92, 2.0, 0.45, 30),
        "ocre": painted("ocre", "c98a3c", "e3b15e", 0.9, 4, 0.3),
        "blanc": painted("blanc", "d8c7a6", "f0e4c8", 0.9, 4, 0.3),
        "noir": painted("noir", "2a1a16", "43302a", 0.85, 4, 0.3),
        "pierre": painted("pierre", "5a4a44", "8b776a", 0.95, 2.2, 0.8, 14),
        "bois": painted("bois", "3d2418", "6b432b", 0.75, 3, 0.5, 20, stretch=(1, 1, 0.12)),
        "laiton": painted("laiton", "b57a2c", "f0c063", 0.38, 5, 0.12, 60, metal=1.0),
        "chaume": painted("chaume", "5e4526", "8d6b3a", 1.0, 5, 0.6, 50),
        "brin_a": painted("brin_a", "a07a3e", "d3ab61", 0.8, 3, 0.0),
        "brin_b": painted("brin_b", "7f5e31", "b08a4a", 0.85, 3, 0.0),
        "brin_c": painted("brin_c", "c59d57", "e8c986", 0.75, 3, 0.0),
        "indigo": painted("indigo", "1d2350", "3a459a", 0.85, 6, 0.3, 90),
        "corde": painted("corde", "8d7450", "bda277", 0.95, 12, 0.6, 70),
        "sol": painted("sol", "8a4022", "b9653a", 0.98, 0.5, 0.7, 7),
        "herbe": painted("herbe", "a8803c", "dcb765", 0.9, 1.5, 0.0),
        "veine": glow("veine", "14c4b0", 2.0),
        "souffle": glow("souffle", "35d8c6", .7),
        "bronze": painted("bronze", "4a2f1c", "8a5c2c", 0.45, 4, 0.2, 50, metal=.8),
        "foyer": glow("foyer", "ff6a10", .9),
        "toile": painted("toile", "c9a874", "ecd9b0", 0.9, 3, 0.3, 90),
        "verre": glass("verre", "f08a24", "ff6a08", .22),
        "braise": glow("braise", "ff7208", 1.1),
        "cristal": glow("cristal", "10bfae", 1.5),
        "eau": glass("eau", "2f8f9a", "17606e", .25, .1),
        "mil": painted("mil", "c9a04a", "ecd08a", 0.95, 9, 0.6, 80),
        "sorgho": painted("sorgho", "6e2a1c", "a5502f", 0.95, 9, 0.6, 80),
        "piment": painted("piment", "9a1f12", "d1452a", 0.8, 9, 0.5, 60),
        "feuille": painted("feuille", "4d5522", "98993f", 0.95, 2.4, 0.8, 24),
        "feuille_claire": painted("feuille_claire", "6c7434", "a5a250", 0.95, 2.4, 0.8, 24),
        "feuille_seche": painted("feuille_seche", "8a6a34", "c79f56", 0.95, 2.4, 0.8, 24),
        "ecorce": painted("ecorce", "4a3426", "7d6048", 0.95, 3, 0.8, 20, stretch=(1, 1, 0.2)),
        "ecorce_claire": painted("ecorce_claire", "7a6353", "b8a08a", 0.95, 2.5, 0.6, 18, stretch=(1, 1, 0.3)),
        "roche_rouge": painted("roche_rouge", "7a3f2c", "bd7a54", 0.95, 1.8, 0.8, 12),
        "plume": painted("plume", "4a3a5c", "7a6a92", 0.8, 6, 0.3, 40),
        "plume_claire": painted("plume_claire", "d8c8b0", "f4ead6", 0.8, 5, 0.3, 40),
        "safran": painted("safran", "c9731c", "f0a63a", 0.7, 6, 0.3, 60),
        "robe": painted("robe", "8a5a38", "c08a5a", 0.85, 2.2, 0.3, 40),
        "corne": painted("corne", "5a4a3c", "cdbb9c", 0.5, 3, 0.2, 30),
        "bure": painted("bure", "5d5238", "8f8058", 0.95, 4, 0.4, 90),
        "garance": painted("garance", "6a1f1a", "a5392c", .85, 8),
        "etoffe": painted("etoffe", "5a2a6e", "8a4aa0", 0.85, 6, 0.3, 90),
    }
