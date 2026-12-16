"""Lance de référence de Kamé : même forme, même échelle et même prise que le jeu.

Le jeu (game/battle/battle_equipment.gd) pose la lance sous l'os RightHand avec la rotation
`rotation_deg`, le décalage `position` et l'échelle taille / 1,70 (1,35 / 1,70 pour Kamé). La
maille (game/battle/armament_mesh.gd) court le long de +Y : manche de -0,35 L à 0,65 L, cuir de
-0,08 à +0,10, lame de 0,65 L à 0,65 L + lame. Les mêmes nombres sont relus ici dans
data/personnages/armes_combat.json.
"""
import json
import math
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

DEPOT = Path(__file__).resolve().parents[3]
TAILLE_KAME = 1.35


def spec():
    data = json.loads((DEPOT / "data/personnages/armes_combat.json").read_text())
    return data["armes"]["lance"], data["palette"]


def echelle():
    return TAILLE_KAME / 1.7


def prise_dans_main():
    """Matrice de la maille dans l'espace glTF de l'os RightHand (comme le BoneAttachment3D)."""
    s, _ = spec()
    rx, ry, rz = (math.radians(v) for v in s["rotation_deg"])
    # Godot : rotation_degrees en ordre YXZ (Basis.from_euler par défaut).
    rot = (Matrix.Rotation(ry, 4, "Y") @ Matrix.Rotation(rx, 4, "X")
           @ Matrix.Rotation(rz, 4, "Z"))
    return Matrix.Translation(Vector(s["position"])) @ rot @ Matrix.Scale(echelle(), 4)


def points_cles():
    """Repères le long de l'axe de la maille (+Y), en mètres de maille avant échelle."""
    s, _ = spec()
    L = s["longueur"]
    return {"talon": -0.35 * L, "fer": 0.65 * L, "pointe": 0.65 * L + s["lame"],
            "rayon": s["rayon"], "lame": s["lame"], "largeur": s["largeur"]}


def _materiau(nom, couleur, metal, rugo):
    m = bpy.data.materials.get("lance_" + nom) or bpy.data.materials.new("lance_" + nom)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    c = tuple(int(couleur[i:i + 2], 16) / 255 for i in (0, 2, 4))
    bsdf.inputs["Base Color"].default_value = (*[x ** 2.2 for x in c], 1)
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Roughness"].default_value = rugo
    m.diffuse_color = (*[x ** 2.2 for x in c], 1)
    return m


def construire(nom="lance_reference"):
    """Maille simplifiée mais fidèle (manche, cuir, viroles, fer) en coordonnées de maille."""
    s, palette = spec()
    p = points_cles()
    r = s["rayon"]
    verts, faces, mats = [], [], []

    def tube(y0, y1, r0, r1, mat, cotes=12):
        base = len(verts)
        for y, rr in ((y0, r0), (y1, r1)):
            for i in range(cotes):
                a = 2 * math.pi * i / cotes
                verts.append((math.cos(a) * rr, y, math.sin(a) * rr))
        for i in range(cotes):
            j = (i + 1) % cotes
            faces.append((base + i, base + j, base + cotes + j, base + cotes + i))
            mats.append(mat)

    tube(p["talon"], p["fer"], r * 1.1, r, 0)
    tube(-0.08, 0.10, r * 1.08, r * 1.03, 1)
    tube(p["talon"] + 0.0, p["talon"] + 0.03, r * 1.2, r * 1.2, 2)
    tube(p["fer"] - 0.05, p["fer"] - 0.005, r * 1.3, r * 1.3, 2)
    # fer en losange, comme ArmamentGeometry.blade (largeur w, épaisseur 0,19 w)
    anneaux = []
    for i in range(9):
        t = i / 8
        w = s["largeur"] * (math.sin(math.pi * (0.18 + t * 0.82)) if t < 1 else 0.008)
        y = p["fer"] + s["lame"] * t
        base = len(verts)
        verts.extend([(-w, y, 0), (0, y, s["largeur"] * 0.19), (w, y, 0),
                      (0, y, -s["largeur"] * 0.19)])
        anneaux.append(base)
    for a, b in zip(anneaux, anneaux[1:]):
        for j in range(4):
            n = (j + 1) % 4
            faces.append((a + j, a + n, b + n, b + j))
            mats.append(3)
    me = bpy.data.meshes.new(nom)
    me.from_pydata(verts, [], faces)
    for nom_m, cle in (("bois", "bois"), ("cuir", "cuir"), ("laiton", "laiton"),
                       ("acier", "acier")):
        c, metal, rugo = palette[cle]
        me.materials.append(_materiau(nom_m, c, metal, rugo))
    for poly, m in zip(me.polygons, mats):
        poly.material_index = m
        poly.use_smooth = True
    ob = bpy.data.objects.new(nom, me)
    return ob
