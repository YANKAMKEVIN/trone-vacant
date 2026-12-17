"""Cuisson de cartes en espace UV (Cycles, CPU) : position monde, normale, attribut de sommet.

On cuit des grandeurs géométriques puis on compose les textures en numpy (motifs.py) : un motif
défini en 3D (bande d'ourlet, soleil sur la poitrine, sourcils) tombe juste quel que soit le
découpage UV. Les texels hors UV restent à NaN.
"""
import bpy
import numpy as np


def _prep():
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.device = 'CPU'
    sc.cycles.samples = 1
    sc.render.bake.margin = 6
    sc.render.bake.use_clear = True


def cuire(obj, taille, source, attribut=None):
    """Carte (taille, taille, 3) de source : 'position', 'normale' ou 'attribut' (couleur de sommet)."""
    _prep()
    img = bpy.data.images.new(f"_cuit_{obj.name}_{source}", taille, taille, float_buffer=True, alpha=True)
    img.generated_color = (0, 0, 0, 0)
    mat = bpy.data.materials.new("_cuisson"); mat.use_nodes = True
    nt = mat.node_tree; nt.nodes.clear()
    sortie = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    if source == "attribut":
        n = nt.nodes.new("ShaderNodeVertexColor"); n.layer_name = attribut
        nt.links.new(n.outputs["Color"], em.inputs["Color"])
    else:
        geo = nt.nodes.new("ShaderNodeNewGeometry")
        nt.links.new(geo.outputs["Position" if source == "position" else "Normal"], em.inputs["Color"])
    nt.links.new(em.outputs[0], sortie.inputs[0])
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = img
    nt.nodes.active = tex
    anciens = [s.material for s in obj.material_slots]
    if not obj.material_slots:
        obj.data.materials.append(mat)
    for s in obj.material_slots:
        s.material = mat
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    # le modificateur d'armature est sans effet au repos ; on cuit la forme de repos
    bpy.ops.object.bake(type='EMIT')
    for s, m in zip(obj.material_slots, anciens):
        s.material = m
    if not anciens:
        obj.data.materials.clear()
    a = np.array(img.pixels[:], dtype=np.float32).reshape(taille, taille, 4)
    bpy.data.images.remove(img); bpy.data.materials.remove(mat)
    out = a[..., :3].copy()
    out[a[..., 3] < 0.5] = np.nan
    return out


def image(nom, rgb, alpha=None):
    """Image Blender (sRGB 8 bits) empaquetée depuis un tableau (H, W, 3) en [0, 1]."""
    h, w, _ = rgb.shape
    a = np.ones((h, w, 1), np.float32) if alpha is None else alpha[..., None]
    rgb = np.nan_to_num(rgb, nan=0.0)
    im = bpy.data.images.new(nom, w, h, alpha=alpha is not None)
    im.pixels.foreach_set(np.concatenate([np.clip(rgb, 0, 1), a], axis=2).astype(np.float32).ravel())
    im.file_format = 'PNG'
    im.pack()
    return im


def assurer_uv(obj, refaire=False):
    if refaire:
        while obj.data.uv_layers:
            obj.data.uv_layers.remove(obj.data.uv_layers[0])
    if not obj.data.uv_layers:
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        obj.select_set(True); bpy.context.view_layer.objects.active = obj
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(island_margin=0.02)
        bpy.ops.object.mode_set(mode='OBJECT')


def poser_texture(obj, im, rugosite=0.8, metal=0.0, nom=None):
    mat = bpy.data.materials.new(nom or (obj.name + "_mat")); mat.use_nodes = True
    nt = mat.node_tree; b = nt.nodes["Principled BSDF"]
    t = nt.nodes.new("ShaderNodeTexImage"); t.image = im
    nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rugosite
    b.inputs["Metallic"].default_value = metal
    obj.data.materials.clear(); obj.data.materials.append(mat)
    return mat


def uv_tunique(obj, centre, bras):
    """UV d'une tunique : cylindre du torse (couture dans le dos) à gauche de l'atlas, un cylindre
    par manche à droite. bras = [(épaule, coude)] en coordonnées monde."""
    import math
    from mathutils import Vector
    me = obj.data
    while me.uv_layers:
        me.uv_layers.remove(me.uv_layers[0])
    uv = me.uv_layers.new(name="UVMap")
    mw = obj.matrix_world
    pts = [mw @ v.co for v in me.vertices]
    zmin = min(p.z for p in pts); zmax = max(p.z for p in pts)
    reperes = []
    for a, b in bras:
        ax = (b - a).normalized()
        e1 = ax.cross(Vector((0, 0, 1))).normalized(); e2 = ax.cross(e1)
        reperes.append((a, ax, e1, e2, (b - a).length))
    for poly in me.polygons:
        c = mw @ poly.center
        manche = None
        for i, (a, ax, e1, e2, L) in enumerate(reperes):
            t = (c - a).dot(ax)
            rad = ((c - a) - ax * t).length
            if t > 0.12 * L and rad < 0.09 and abs(c.x) > abs(a.x):
                manche = i
        coords = []
        for li in poly.loop_indices:
            p = pts[me.loops[li].vertex_index]
            if manche is None:
                ang = math.atan2(p.x - centre.x, -(p.y - centre.y))
                coords.append([ang, p.z])
            else:
                a, ax, e1, e2, L = reperes[manche]
                q = p - a
                coords.append([math.atan2(q.dot(e2), q.dot(e1)), q.dot(ax) / L])
        angs = [c_[0] for c_ in coords]
        if max(angs) - min(angs) > math.pi:
            for c_ in coords:
                if c_[0] < 0:
                    c_[0] += 2 * math.pi
        for li, (ang, h) in zip(poly.loop_indices, coords):
            if manche is None:
                u = 0.02 + (ang + math.pi) / (2 * math.pi) * 0.62
                v = 0.02 + (h - zmin) / (zmax - zmin) * 0.96
            else:
                u = 0.66 + (ang + math.pi) / (2 * math.pi) * 0.32
                v = (0.52 if manche == 0 else 0.02) + max(0.0, min(1.0, h)) * 0.46
            uv.data[li].uv = (u, v)
