"""Exporte les pièces des Savanes pour le jeu : python jeu_savanes.py [pièce…] (module bpy).

Chaque pièce sort en trois finesses, `<pièce>_haut.glb` (S24), `<pièce>.glb` (S21) et `<pièce>_loin.glb`
(au-delà de 50 m : un seul maillage immobile). Une seule matière
par nœud, lue par `game/world/wind_kit.gdshader` : couleur et occlusion dans les sommets, UV = (métal,
lueur). La paille garde de vraies UV (texture de chaume). Les nœuds `tourne_*` tournent, `flotte` monte
et descend ([WindKit])."""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree

import alleger_glb
import betes_savanes as betes
import brousse
import grand_grenier
import lieux_vent
import maisons_vent
import nature_savanes as nature
import pieces
import savanes
import toit_tour
import vent

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/savanes")
PALETTE = pieces.palette  # une autre région donne la sienne (jeu_foret.py)
STRAW = ("chaume", "brin_a", "brin_b", "brin_c")
RAYS = 20
TINY = ("case_pierre", "puits_pierre", "case_porte", "porte_dalle", "stele_caillou", "etal_frange", "case_arc_lumiere")


def linear(hexa):
    return Vector(pieces._rgb(hexa)[:3])


def hemisphere(rng):
    out = []
    for _ in range(RAYS):
        a, z = rng.uniform(0, math.tau), math.sqrt(rng.random())
        r = math.sqrt(1 - z * z)
        out.append(Vector((math.cos(a) * r, math.sin(a) * r, z)))
    return out


def gather(graph):
    """Tous les maillages, formes finales, en repère du monde : [(objet, nœud mobile, sommets, faces…)]."""
    out = []
    for ob in list(bpy.context.scene.objects):
        if ob.type not in ("MESH", "CURVE"):
            continue
        # De loin, les fils et les petites pierres ne sont plus que du bruit.
        if pieces.F.get("mince") and (ob.type == "CURVE" and ob.data.bevel_depth < pieces.F["mince"] or ob.name.startswith(TINY)):
            continue
        ev = ob.evaluated_get(graph)
        me = ev.to_mesh()
        me.calc_loop_triangles()
        mat = ob.data.materials[0]
        world = ob.matrix_world
        turn = world.to_3x3().inverted().transposed()
        verts = [world @ v.co for v in me.vertices]
        uv = me.uv_layers.active.data if me.uv_layers.active and mat.name in STRAW else None
        tris = []
        for t in me.loop_triangles:
            tris.append((tuple(t.vertices), [(turn @ Vector(n)).normalized() for n in t.split_normals],
                         [tuple(uv[k].uv) for k in t.loops] if uv else None))
        out.append((ob, mat, verts, tris))
        ev.to_mesh_clear()
    return out


def mover(ob):
    """Le nœud mobile le plus proche au-dessus de l'objet (les vides de `vent.empty`)."""
    p = ob.parent
    while p is not None:
        if p.type == "EMPTY":
            return p
        p = p.parent
    return None


LEVELS = (("haut", "_haut"), ("leger", ""), ("loin", "_loin"))


def export(name, build, seed, floats, ground=True, levels=LEVELS):
    for level, suffix in levels:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        import addon_utils
        addon_utils.enable("io_scene_gltf2")
        pieces.finesse(level)
        rng = random.Random(seed)
        m = PALETTE()
        build(m, rng)
        bpy.context.view_layer.update()
        parts = gather(bpy.context.evaluated_depsgraph_get())
        # Occlusion : lancers de rayons courts contre la pièce entière et le sol.
        verts, polys = [], []
        for _, mat, vs, tris in parts:
            base = len(verts)
            verts += vs
            polys += [tuple(base + i for i in t[0]) for t in tris]
        base = len(verts)
        if ground:
            verts += [Vector((x, y, 0)) for x, y in ((-60, -60), (60, -60), (60, 60), (-60, 60))]
            polys += [(base, base + 1, base + 2), (base, base + 2, base + 3)]
        tree = BVHTree.FromPolygons(verts, polys)
        dirs = hemisphere(random.Random(3))
        groups = {}
        for ob, mat, vs, tris in parts:
            hub = mover(ob)
            key = (hub.name if hub else ("flotte" if ob.name.startswith(floats) else "corps"),
                   "paille" if mat.name in STRAW else "matiere")
            if level == "loin":
                key = ("corps", "matiere")
            groups.setdefault(key, []).append((ob, mat, vs, tris))
        empties = {o.name: o.matrix_world.copy() for o in bpy.context.scene.objects if o.type == "EMPTY"}
        if level == "loin":
            empties = {}
        parents = {o.name: (o.parent.name if o.parent else None) for o in bpy.context.scene.objects if o.name in empties}
        afloat = {n: n.startswith(floats) for n in empties}
        bpy.ops.object.select_all(action="SELECT")
        bpy.ops.object.delete()
        root = {}
        total = 0
        for (node, kind), items in sorted(groups.items()):
            pts, faces, cols, uvs, norms, seen = [], [], [], [], [], {}
            inv = empties[node].inverted() if node in empties else None
            spin = inv.to_3x3() if inv else None
            for ob, mat, vs, tris in items:
                dark, light = linear(mat.get("sombre", "808080")), linear(mat.get("clair", "808080"))
                if level == "loin" and mat.name in STRAW:
                    # Sans sa texture, la paille garde le brun qu'elle a de près : aucun saut de couleur.
                    dark, light = linear("38220f"), linear("5f3d20")
                metal, shine, still = mat.get("metal", 0.0), mat.get("lueur", 0.0), 1.0 - mat.get("souple", 0.0)
                grain, moss = mat.get("fil", 1.0), linear(mat["mousse"]) if "mousse" in mat else None
                cache = {}
                for ids, ns, uv in tris:
                    f = []
                    for k, i in enumerate(ids):
                        n = ns[k]
                        ao = cache.get((i, tuple(round(c, 1) for c in n)))
                        if ao is None:
                            ao = 1.0
                            if shine < .9:
                                q = n.to_track_quat("Z", "Y")
                                hit = sum(1 for d in dirs if tree.ray_cast(vs[i] + n * .02, q @ d, 1.4)[0] is not None)
                                ao = 1.0 - .72 * hit / RAYS
                            cache[(i, tuple(round(c, 1) for c in n))] = ao
                        t = min(1, max(0, .5 + .9 * noise.noise(Vector((vs[i].x, vs[i].y, vs[i].z * grain)) * 1.7)))
                        # Paille : la texture porte la couleur, le sommet ne garde que l'ombre et un peu de variété.
                        c = Vector((1, .97, .9)) * (.7 + .3 * t) * ao ** .6 if kind == "paille" else dark.lerp(light, t) * ao
                        if moss:  # la mousse monte au pied des troncs et se couche sur le dessus des racines
                            c = c.lerp(moss * ao, min(1, max(0, (1.5 - vs[i].z * .32 + 1.2 * noise.noise(vs[i] * .9)) * (.35 + .65 * max(0, n.z)))) * .85)
                        at = inv @ vs[i] if inv else vs[i]
                        out = (spin @ n).normalized() if inv else n
                        tex = uv[k] if uv else ((0.5, 0.5) if kind == "paille" else (metal, shine))
                        near = level != "loin"  # de loin, deux sommets presque pareils n'en font qu'un
                        same = (*(round(x, 4 if near else 2) for x in at), *(round(x, 2 if near else 0) for x in out),
                                *(round(x, 3 if near else 1) for x in tex), round(c.x, 2 if near else 1), still)
                        if same not in seen:
                            seen[same] = len(pts)
                            pts.append(at)
                            norms.append(out)
                            cols.append((c.x, c.y, c.z, still))
                            uvs.append(tex)
                        f.append(seen[same])
                    if len(set(f)) < 3:
                        continue
                    faces.append(tuple(f))
            me = bpy.data.meshes.new(f"{node}_{kind}")
            me.from_pydata([tuple(p) for p in pts], [], faces)
            layer = me.uv_layers.new(name="UV")
            attr = me.color_attributes.new("Couleur", "FLOAT_COLOR", "POINT")
            for loop in me.loops:
                layer.data[loop.index].uv = uvs[loop.vertex_index]
            attr.data.foreach_set("color", [c for col in cols for c in col])
            me.shade_smooth()
            me.normals_split_custom_set_from_vertices([tuple(n) for n in norms])
            mat = bpy.data.materials.get(kind) or bpy.data.materials.new(kind)
            me.materials.append(mat)
            ob = bpy.data.objects.new(f"{node}_{kind}", me)
            bpy.context.collection.objects.link(ob)
            if level == "loin" and len(faces) > 6000:  # la citadelle vue de cent mètres : la moitié des facettes suffit
                thin = ob.modifiers.new("Alleger", "DECIMATE")
                thin.ratio = .5
            root.setdefault(node, []).append(ob)
            total += len(faces)
        hold = bpy.data.objects.new("flotte", None)
        bpy.context.collection.objects.link(hold)
        hubs = {}
        for n, world in empties.items():
            e = bpy.data.objects.new("tourne_" + n, None)
            bpy.context.collection.objects.link(e)
            hubs[n] = e
        for n, e in hubs.items():
            up = parents[n]
            e.parent = hubs[up] if up else (hold if afloat[n] else None)
            e.matrix_local = (empties[up].inverted() @ empties[n]) if up else empties[n]
        for node, obs in root.items():
            for ob in obs:
                ob.parent = hold if node == "flotte" else hubs.get(node)
        os.makedirs(OUT, exist_ok=True)
        path = os.path.abspath(os.path.join(OUT, f"{name}{suffix}.glb"))
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, export_materials="PLACEHOLDER",
                                  export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_animations=False, export_apply=True)
        alleger_glb.slim(path)
        print("PIECE", name + suffix, "triangles", total, "nœuds", len(groups), "Ko", os.path.getsize(path) // 1024)


PIECES = {
    "case_fleur": (savanes.case, 7, ("case_coeur",)),
    "grenier_vent": (savanes.grenier, 11,
                     ("grenier_jarre", "grenier_frise", "grenier_filet", "grenier_cotes", "grenier_veines", "grenier_toit",
                      "grenier_coupe", "grenier_couronne", "grenier_contre", "grenier_coeur")),
    "case_jumelle": (maisons_vent.twin, 5, ("rien",)),
    "maison_terrasse": (maisons_vent.terrace, 5, ("rien",)),
    "longue_maison": (maisons_vent.longhouse, 5, ("rien",)),
    "atelier_vent": (maisons_vent.workshop, 5, ("rien",)),
    "sechoir": (maisons_vent.rack, 5, ("rien",)),
    "charrette": (maisons_vent.cart, 5, ("rien",)),
    "jarres": (maisons_vent.jars, 5, ("rien",)),
    "banc_conseil": (maisons_vent.bench, 5, ("rien",)),
    "arbre_palabre": (maisons_vent.council_tree, 5, ("rien",)),
    "toit_vent": (toit_tour.rooftop, 6, ("rien",), False),
    "tour_voiles": (lambda m, rng: vent.tower(m, (0, 0, 0), 15.0), 5, ("rien",)),
    "lampe_vent": (lambda m, rng: vent.lamp("lampe", (0, 0, 0), m), 3, ("lampe_cristal", "lampe_cercle")),
    "porte_vent": (lieux_vent.gate, 4, ("porte_coeur",)),
    "enceinte_vent": (lieux_vent.enclosure, 4, ("rien",)),
    "etal_grains": (lambda m, rng: lieux_vent.stall(m, rng, "etoffe", "toile", "grains"), 4, ("rien",)),
    "etal_tissus": (lambda m, rng: lieux_vent.stall(m, rng, "indigo", "ocre", "tissus"), 4, ("rien",)),
    "puits_vent": (lieux_vent.well, 4, ("vasque",)),
    "pont_vent": (lieux_vent.bridge, 4, ("rien",), False),
    "grand_grenier": (grand_grenier.citadel, 4, ("rien",)),
    "acacia": (nature.acacia, 4, ("rien",)),
    "acacia_b": (lambda m, rng: nature.acacia(m, rng, 3, .9, 5.4, 3.4, 8), 8, ("rien",)),
    "acacia_c": (lambda m, rng: nature.acacia(m, rng, 1, .2, 7.6, 2.8, 5), 15, ("rien",)),
    "baobab": (nature.baobab, 4, ("rien",)),
    "buisson": (nature.bush, 4, ("rien",)),
    "bois_mort": (nature.dead_wood, 4, ("rien",)),
    "eboulis": (nature.scree, 4, ("rien",)),
    "eboulis_b": (nature.scree, 23, ("rien",)),
    "termitiere": (nature.termite, 4, ("rien",)),
    "voilier": (betes.sail_bird, 4, ("rien",), False),
    "zebu": (betes.zebu, 4, ("rien",)),
    "bouche_caves": (nature.cave_mouth, 4, ("rien",)),
    "tour_guet": (brousse.watchtower, 4, ("guet_feu",)),
    "tente": (brousse.tent, 4, ("rien",)),
    "pierre_rois": (brousse.standing_stone, 4, ("rien",)),
    "four_vent": (brousse.kiln, 4, ("rien",)),
    "chaos_roche": (brousse.boulder, 4, ("rien",)),
}

if __name__ == "__main__":
    # Sans argument : tout ; sinon les pièces nommées.
    for key in sys.argv[1:] or PIECES:
        export(key, *PIECES[key])
