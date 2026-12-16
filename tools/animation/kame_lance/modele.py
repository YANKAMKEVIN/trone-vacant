"""Import du GLB d'origine de Kamé et correspondance espace glTF de nœud → os Blender."""
import json
import struct
from pathlib import Path

import bpy
from mathutils import Matrix, Quaternion, Vector

DEPOT = Path(__file__).resolve().parents[3]
GLB = DEPOT / "assets/personnages/kame/kame.glb"
# glTF (Y en haut) → Blender (Z en haut) : (x, y, z) → (x, -z, y)
AXES = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))


def lire_gltf(chemin=GLB):
    data = Path(chemin).read_bytes()
    taille = struct.unpack_from("<I", data, 12)[0]
    return json.loads(data[20:20 + taille])


def matrices_monde_gltf(gltf):
    """Matrice monde de repos de chaque nœud nommé (espace glTF)."""
    nodes = gltf["nodes"]
    parent = {}
    for i, n in enumerate(nodes):
        for c in n.get("children", []):
            parent[c] = i

    def locale(n):
        if "matrix" in n:
            m = n["matrix"]
            return Matrix([m[0:4], m[4:8], m[8:12], m[12:16]]).transposed()
        t = Vector(n.get("translation", (0, 0, 0)))
        x, y, z, w = n.get("rotation", (0, 0, 0, 1))
        s = n.get("scale", (1, 1, 1))
        return (Matrix.Translation(t) @ Quaternion((w, x, y, z)).to_matrix().to_4x4()
                @ Matrix.Diagonal((*s, 1)))

    res = {}
    for i, n in enumerate(nodes):
        m = locale(n)
        j = i
        while j in parent:
            j = parent[j]
            m = locale(nodes[j]) @ m
        res[n.get("name", str(i))] = m
    return res


def importer():
    avant = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(GLB), bone_heuristic="BLENDER")
    nouveaux = [o for o in bpy.data.objects if o not in avant]
    arm = next(o for o in nouveaux if o.type == "ARMATURE")
    corps = next(o for o in nouveaux if o.type == "MESH" and o.name == "kame")
    return arm, corps, nouveaux


def correction(arm, os_nom, gltf_monde):
    """C tel que monde_blender(nœud glTF) = monde(os Blender) @ C, constant en pose."""
    b = arm.data.bones[os_nom]
    return (arm.matrix_world @ b.matrix_local).inverted() @ AXES @ gltf_monde[os_nom]
