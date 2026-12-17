"""Repères du visage pointés sur les vues de reperes_vues.py → points 3D : indices de sommets du corps
MPFB (stables d'un réglage à l'autre, même topologie) et coordonnées de la sculpture dans son propre
repère (celui du GLB). Écrit « reperes » dans le réglage tete_sculptee de kame_enfant.json.

blender -b --factory-startup -noaudio <reperes.blend> --python tools/assets/mpfb/reperes_points.py -- <reperes_cameras.json> <pixels.json>
pixels.json : {"mpfb": {nom: [x, y]}, "sculpture": {nom: [x, y]}} pointés sur la vue de face.
"""
import json, os, sys
import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
cams = json.load(open(argv[0]))["cameras"]
pixels = json.load(open(argv[1]))
ICI = os.path.dirname(os.path.abspath(__file__))


def rayon(cam, x, y):
    c = {k: Vector(v) for k, v in cam.items() if k in ("origine", "droite", "haut", "arriere")}
    e = cam["ortho"] / cam["px"]
    o = c["origine"] + c["droite"] * ((x - cam["px"] / 2) * e) + c["haut"] * ((cam["px"] / 2 - y) * e)
    return o, -c["arriere"]


dg = bpy.context.evaluated_depsgraph_get()
sortie = {"source": {}, "cible": {}}
for nom, objet, cle in (("mpfb", bpy.data.objects["KameEnfant"], "source"),
                        ("sculpture", bpy.data.objects["Sculpture"], "cible")):
    inv = objet.matrix_world.inverted()
    for repere, (x, y) in pixels[nom].items():
        o, d = rayon(cams[f"{nom}_face"], x, y)
        ok, p, _, face = objet.ray_cast(inv @ o, (inv.to_3x3() @ d).normalized())
        if not ok:
            raise SystemExit(f"{nom} / {repere} : le rayon ne touche pas")
        if cle == "source":
            sortie[cle][repere] = min(objet.data.polygons[face].vertices,
                                      key=lambda i: (objet.data.vertices[i].co - p).length)
        else:
            sortie[cle][repere] = [round(c, 5) for c in p]      # repère du GLB importé (objet)
p = os.path.join(ICI, "kame_enfant.json")
reg = json.load(open(p))
reg["tete_sculptee"]["reperes"] = sortie
open(p, "w").write(json.dumps(reg, ensure_ascii=False, indent=1) + "\n")
print("REPERES_POINTS", json.dumps(sortie))
