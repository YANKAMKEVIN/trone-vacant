"""Rendus de contrôle en arrière-plan : caméras fixes face, profil, trois quarts (sans effets)."""
import math

import bpy
from mathutils import Vector

VUES = {  # direction depuis laquelle on regarde Kamé (il fait face à -Y)
    "face": Vector((0, -1, 0)),
    "profil": Vector((-1, 0, 0)),
    "trois_quarts": Vector((-0.75, -0.66, 0)),
}


def preparer_scene(scene, largeur=900, hauteur=900, moteur="BLENDER_WORKBENCH"):
    scene.render.engine = moteur
    scene.render.resolution_x = largeur
    scene.render.resolution_y = hauteur
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = False
    if moteur == "BLENDER_WORKBENCH":
        sh = scene.display.shading
        sh.light = "STUDIO"
        sh.color_type = "TEXTURE"
        sh.show_shadows = True
        sh.show_cavity = True
        sh.cavity_type = "WORLD"
        sh.show_object_outline = True
        sh.background_type = "VIEWPORT"
        sh.background_color = (0.86, 0.84, 0.80)
    if scene.world is None:
        scene.world = bpy.data.worlds.new("monde")
    sol = bpy.data.objects.get("sol_controle")
    if sol is None:
        bpy.ops.mesh.primitive_plane_add(size=4)
        sol = bpy.context.active_object
        sol.name = "sol_controle"
        mat = bpy.data.materials.new("sol_controle")
        mat.diffuse_color = (0.55, 0.52, 0.47, 1)
        sol.data.materials.append(mat)
        # quadrillage de 25 cm pour lire les appuis
        for i in range(-8, 9):
            for axe in (0, 1):
                bpy.ops.mesh.primitive_cube_add(size=1)
                t = bpy.context.active_object
                t.name = f"trait_{axe}_{i}"
                t.scale = (4, 0.004, 0.001) if axe == 0 else (0.004, 4, 0.001)
                t.location = (0, i * 0.25, 0.001) if axe == 0 else (i * 0.25, 0, 0.001)
                t.data.materials.append(bpy.data.materials.get("trait") or _trait())
                t.parent = sol
    return sol


def _trait():
    m = bpy.data.materials.new("trait")
    m.diffuse_color = (0.38, 0.36, 0.33, 1)
    return m


def camera(scene, vue, cible=Vector((0, -0.25, 0.72)), echelle=2.3, distance=6.0):
    cam = bpy.data.objects.get("cam_" + vue)
    if cam is None:
        cam = bpy.data.objects.new("cam_" + vue, bpy.data.cameras.new("cam_" + vue))
        scene.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = echelle
    d = VUES[vue].normalized()
    cam.location = cible + d * distance
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    return cam


def image(scene, vue, chemin, **kw):
    camera(scene, vue, **kw)
    scene.render.filepath = str(chemin)
    bpy.ops.render.render(write_still=True)
