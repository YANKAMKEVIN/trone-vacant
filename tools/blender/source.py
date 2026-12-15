"""Pièces du sanctuaire de la Source, d'après CH3_TERRASSES_JOUR, CH3_BASSIN_MATIN et
CH3_COUR_MATIN : paroi moussue, mur de terrasse en pierre claire appareillée, parterre fleuri,
pilier à glyphes bleus, margelle sculptée.

Usage : blender -b -P tools/blender/source.py -- <dossier de sortie> [pièce…]
"""
import math
import os
import random
import sys

from mathutils import Vector, noise

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier as a  # noqa: E402


def pierre_claire(nom="pierre_claire", clair="e2d6b8", sombre="a9987a"):
    return a.matiere(nom, clair, sombre, grain=(5.0, 5.0, 5.0))


def mousse():
    return a.matiere("mousse", "7f9a3a", "40581c", grain=(12.0, 12.0, 12.0))


def roche_moussue():
    """Roche grise dont les replats (normale vers le haut) verdissent."""
    material = a.matiere("roche_moussue", "a39a86", "5e584c", grain=(1.2, 1.2, 2.6), detail=8.0)
    nodes, links = material.node_tree.nodes, material.node_tree.links
    if "replat" in nodes:
        return material
    bsdf = nodes["Principled BSDF"]
    rock = bsdf.inputs["Base Color"].links[0].from_socket
    geometry = nodes.new("ShaderNodeNewGeometry")
    split = nodes.new("ShaderNodeSeparateXYZ")
    links.new(geometry.outputs["Normal"], split.inputs[0])
    patch = nodes.new("ShaderNodeTexNoise")
    patch.inputs["Scale"].default_value = 0.55
    patch.inputs["Detail"].default_value = 6.0
    links.new(geometry.outputs["Position"], patch.inputs["Vector"])
    total = nodes.new("ShaderNodeMath")
    links.new(split.outputs["Z"], total.inputs[0])
    links.new(patch.outputs["Fac"], total.inputs[1])
    ramp = nodes.new("ShaderNodeMapRange")
    ramp.name = "replat"
    ramp.inputs["From Min"].default_value = 0.68
    ramp.inputs["From Max"].default_value = 0.92
    links.new(total.outputs[0], ramp.inputs["Value"])
    mix = nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    links.new(ramp.outputs["Result"], mix.inputs["Factor"])
    links.new(rock, mix.inputs["A"])
    mix.inputs["B"].default_value = a._rgb("5f7a2a")
    links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
    return material


def paroi(nx=30, nz=38, touffes=26):
    """Paroi rocheuse à strates, pied sous le sol ; 12 × 16 m (de -4 à 12)."""
    rng = random.Random(3)
    verts, faces = [], []
    offsets = [rng.uniform(-0.3, 0.3) for _ in range(nz + 1)]
    for j in range(nz + 1):
        z = -4.0 + 16.0 * j / nz
        for i in range(nx + 1):
            x = -6.0 + 12.0 * i / nx
            big = noise.noise(Vector((x * 0.28, z * 0.16, 1.7))) * 1.7
            column = abs(noise.noise(Vector((x * 0.85, z * 0.12, 9.1)))) * -1.5
            strata = (math.floor(z / 1.15 + noise.noise(Vector((x * 0.3, z * 0.3, 4.0))) * 1.3) % 2) * 0.35
            grain = noise.noise(Vector((x * 2.3, z * 2.3, 5.5))) * 0.22
            edge = max(0.0, (abs(x) - 4.6) / 1.4)
            top = max(0.0, (z - 8.0 - noise.noise(Vector((x * 0.5, 0.0, 2.0))) * 3.0) / 4.0)
            y = big + column - strata - grain + edge ** 2 * 1.6 + top ** 1.5 * 2.4 - (12.0 - z) * 0.07
            crest = noise.noise(Vector((x * 0.55, 7.0, 0.0))) * 1.8 if j == nz else 0.0
            verts.append((x + offsets[j] * 0.4, y, z + crest))
    for j in range(nz):
        for i in range(nx):
            p = j * (nx + 1) + i
            faces.append((p, p + 1, p + nx + 2, p + nx + 1))
    a.objet("paroi", verts, faces, roche_moussue())
    for _ in range(touffes):
        x, z = rng.uniform(-5.2, 5.2), rng.uniform(1.0, 11.0)
        big = noise.noise(Vector((x * 0.28, z * 0.16, 1.7))) * 1.7
        y = big - (12.0 - z) * 0.07 - 0.55
        s = rng.uniform(0.3, 0.7)
        a.tourne([(0.1 * s, -0.5 * s), (0.9 * s, -0.15 * s), (0.75 * s, 0.25 * s), (0.15 * s, 0.45 * s)],
                 (x, y, z), mousse(), cotes=8)
        for _ in range(4):
            dx = rng.uniform(-0.6, 0.6) * s
            drop = rng.uniform(0.5, 1.8)
            a.barre([(x + dx, y - 0.6 * s, z - 0.1), (x + dx + 0.05, y - 0.75 * s, z - drop * 0.5),
                     (x + dx, y - 0.65 * s, z - drop)], [0.05, 0.03, 0.004], mousse(), cotes=3, lisse=False)


def mur_terrasse():
    """Mur de soutènement : trois rangs de pierres claires appareillées et couvertine ; 3,4 × 0,9 m."""
    rng = random.Random(7)
    teintes = [pierre_claire(), pierre_claire("pierre_ocre", "d8c49c", "9a8260"),
               pierre_claire("pierre_grise", "cfc8b4", "938a74")]
    for row in range(3):
        x = -1.7
        while x < 1.68:
            w = min(rng.uniform(0.38, 0.7), 1.7 - x)
            a.bloc((w - 0.03, 0.56 + rng.uniform(-0.04, 0.05), 0.235), (x + w / 2, rng.uniform(-0.02, 0.02),
                   0.12 + row * 0.25), rng.choice(teintes), 0.045)
            x += w
    x = -1.73
    while x < 1.7:
        w = min(rng.uniform(0.6, 0.9), 1.73 - x)
        a.bloc((w - 0.02, 0.7, 0.14), (x + w / 2, 0, 0.83), teintes[0], 0.035)
        x += w
    for _ in range(14):
        x, z = rng.uniform(-1.6, 1.6), rng.choice((0.0, 0.05, 0.86))
        a.tourne([(0.03, 0), (rng.uniform(0.1, 0.2), 0.03), (0.02, 0.09)], (x, -0.3, z), mousse(), cotes=6)


def parterre():
    """Parterre fleuri : terre, touffes vertes et fleurs ; 2 × 0,8 m."""
    rng = random.Random(13)
    a.bloc((2.0, 0.8, 0.12), (0, 0, 0.06), a.matiere("terreau", "6a4628", "3a2414", grain=(9.0, 9.0, 9.0)), 0.03)
    feuilles = [a.matiere("feuille", "6f9a3c", "39601c", grain=(9.0, 9.0, 9.0)),
                a.matiere("feuille_pale", "8fae6a", "567a3a", grain=(9.0, 9.0, 9.0))]
    fleurs = [a.matiere(n, c, s) for n, c, s in (("bleue", "8aa6f0", "5a70c0"), ("blanche", "f4f0e4", "cfc8b0"),
                                                 ("rose", "e88aa8", "b85a78"))]
    for i in range(10):
        x = -0.85 + 1.7 * ((i % 5) / 4.0) + rng.uniform(-0.08, 0.08)
        y = (-0.18 if i < 5 else 0.18) + rng.uniform(-0.06, 0.06)
        h = rng.uniform(0.18, 0.42)
        kind = feuilles[i % 2]
        for _ in range(6):
            t = rng.uniform(0, math.tau)
            r = rng.uniform(0.06, 0.22)
            tip = (x + r * math.cos(t), y + r * math.sin(t), 0.1 + h * rng.uniform(0.5, 1.0))
            a.barre([(x, y, 0.1), ((x + tip[0]) / 2, (y + tip[1]) / 2, tip[2] * 0.85), tip],
                    [0.014, 0.06, 0.003], kind, cotes=3, lisse=False)
        if i % 3 != 1:
            color = fleurs[i % 3]
            for _ in range(4):
                a.tourne([(0.008, -0.01), (0.045, 0.008), (0.008, 0.02)],
                         (x + rng.uniform(-0.13, 0.13), y + rng.uniform(-0.13, 0.13), 0.12 + h * rng.uniform(0.85, 1.15)),
                         color, cotes=4)


def pilier():
    """Pilier de pierre claire à bandeau et glyphes bleus, coiffé de mousse ; 5 m."""
    a.bloc((1.3, 1.1, 0.35), (0, 0, 0.17), pierre_claire(), 0.08)
    bleu = a.matiere("bandeau", "2f4f8a", "1a2e58", grain=(6.0, 6.0, 6.0))
    a.bloc((1.0, 0.84, 1.0), (0, 0, 0.85), bleu, 0.06)
    for k, (w, h, z) in enumerate(((0.94, 1.15, 1.92), (0.9, 1.15, 3.09), (0.86, 0.85, 4.11))):
        a.bloc((w, w * 0.86, h - 0.03), (0.02 * (-1) ** k, 0, z), pierre_claire(), 0.07)
    a.bloc((1.18, 1.0, 0.32), (0, 0, 4.7), pierre_claire("chapiteau", "d8ccae", "9c8c6e"), 0.09)
    glyphe = a.lueur("glyphe", "6fd8ff", 1.8)
    rng = random.Random(19)
    for z in (1.55, 2.3, 3.1, 3.9):
        y = -0.46 if z < 2.4 else -0.43
        kind = rng.randrange(3)
        if kind == 0:
            pts = [(0.17 * math.cos(t), y, z + 0.17 * math.sin(t)) for t in (math.tau * i / 14 for i in range(15))]
            a.barre(pts, 0.018, glyphe, cotes=4)
            a.barre([(0, y, z - 0.08), (0, y, z + 0.08)], 0.018, glyphe, cotes=4)
        elif kind == 1:
            a.barre([(-0.15, y, z - 0.15), (0, y, z + 0.16), (0.15, y, z - 0.15), (-0.1, y, z - 0.02)], 0.018,
                    glyphe, cotes=4)
        else:
            for dx in (-0.11, 0.0, 0.11):
                a.barre([(dx, y, z - 0.14), (dx + 0.05, y, z), (dx, y, z + 0.14)], 0.016, glyphe, cotes=4)
    for x, y, z, s in ((0.3, 0.1, 4.92, 0.55), (-0.35, -0.2, 4.9, 0.4), (0.45, -0.35, 0.36, 0.3)):
        a.tourne([(s, -0.06), (0.8 * s, 0.1), (0.15 * s, 0.22 * s)], (x, y, z), mousse(), cotes=9)
        for k in range(5):
            dx = x + rng.uniform(-s, s) * 0.8
            drop = rng.uniform(0.3, 1.3) if z > 1 else 0.1
            a.barre([(dx, y - 0.5, z), (dx + 0.04, y - 0.54, z - drop * 0.5), (dx, y - 0.5, z - drop)],
                    [0.035, 0.022, 0.003], mousse(), cotes=3, lisse=False)


def anneau(r_int, r_ext, z_bas, z_haut, material, n=40):
    verts, faces = [], []
    for r, z in ((r_ext, z_bas), (r_ext, z_haut), (r_int, z_haut), (r_int, z_bas)):
        verts += [(r * math.cos(math.tau * i / n), r * math.sin(math.tau * i / n), z) for i in range(n)]
    for k in range(4):
        for i in range(n):
            p, q = k * n + i, k * n + (i + 1) % n
            r_, s = ((k + 1) % 4) * n + (i + 1) % n, ((k + 1) % 4) * n + i
            faces.append((p, q, r_, s))
    a.objet("anneau", verts, faces, material)


def margelle():
    """Margelle ronde sculptée du bassin : pierre claire, frise de vagues, eau turquoise ; 5,2 m."""
    anneau(2.05, 2.45, 0.0, 0.55, pierre_claire())
    anneau(1.95, 2.62, 0.55, 0.74, pierre_claire("levre", "ece2c6", "bcae8e"))
    anneau(2.05, 2.62, 0.0, 0.12, pierre_claire("socle", "cabc9a", "8e7e60"))
    trait = a.matiere("frise", "8e7c5c", "5e4e34")
    for k in range(20):
        t0 = math.tau * k / 20
        pts = []
        for i in range(13):
            u = i / 12.0
            t = t0 + u * 0.27
            curl = math.sin(u * math.pi * 1.6)
            pts.append((2.47 * math.cos(t), 2.47 * math.sin(t), 0.2 + 0.24 * curl * (1 - 0.3 * u)))
        a.barre(pts, 0.025, trait, cotes=4)
    eau = a.lueur("eau", "38b6b0", 0.55)
    n = 40
    a.objet("eau", [(2.06 * math.cos(math.tau * i / n), 2.06 * math.sin(math.tau * i / n), 0.6) for i in range(n)],
            [tuple(range(n))], eau)


PIECES = {
    "paroi_moussue": (paroi, 1024, 0.55),
    "paroi_lointaine": (lambda: paroi(18, 22, 10), 512, 0.55),
    "mur_terrasse": (mur_terrasse, 512, 0.6),
    "parterre_fleuri": (parterre, 512, 0.35),
    "pilier_glyphes_bleus": (pilier, 512, 0.6),
    "margelle_source": (margelle, 512, 0.55),
}


def main():
    rest = sys.argv[sys.argv.index("--") + 1:]
    folder, names = os.path.abspath(rest[0]), rest[1:] or list(PIECES)
    os.makedirs(folder, exist_ok=True)
    for name in names:
        build, size, occlusion = PIECES[name]
        a.vider()
        build()
        a.finir(name, os.path.join(folder, name + ".glb"), size, occlusion)


if __name__ == "__main__":
    main()
