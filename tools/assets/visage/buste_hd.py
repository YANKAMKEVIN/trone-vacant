#!/usr/bin/env python3
"""Buste HD d'un héros (lot B3 suite, tenues de près, docs/tech/visage.md « Buste »).

En gros plan de dialogue, le col, les épaules et le haut de la tenue occupent la moitié de
l'image ; ils n'ont que ~8 px/cm dans la texture Meshy du corps (2 048 px pour tout le corps) :
broderies baveuses, cols flous. Même chaîne que le visage (cuisson.py), sans toucher à la
géométrie ni au squelette :
1. détache le haut du corps (sous le visage, jusqu'à [HAUTEUR] m sous le col ; ni bras ni mains)
   dans un nœud « Buste » qui suit la même peau ;
2. lui donne une carte UV à lui (longitude autour du torse ; élévation au-dessus du centre de la
   poitrine pour les épaules, hauteur en dessous) et une texture 2 048 × 1 024, cuite depuis la
   texture d'origine puis depuis la vue de face repeinte (`--repeint`), fondue vers l'origine
   sur deux anneaux au bord (raccord avec le corps) ;
3. cuit son masque de peau (`<id>_buste_peau.png`, `masque_buste` de data/personnages/peau.json).

Usage :
  buste_hd.py assets/personnages/<id>/<id>.glb --vues DOSSIER   # vues à repeindre, GLB intact
  buste_hd.py assets/personnages/<id>/<id>.glb [--repeint DOSSIER]
Le script refuse un GLB qui a déjà son buste (repartir du GLB de git pour refaire).
"""
from __future__ import annotations

import argparse
import io
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
from cuisson import bake, render_view, view_frame  # noqa: E402
from glb_alleger import accessor_array, read_glb  # noqa: E402
from maillage import boundary_vertices, head_uv, ring_distance, weld  # noqa: E402
from raster import bilinear  # noqa: E402
import visage_hd  # noqa: E402

ROOT = HERE.parents[2]
NODE_NAME = "Buste"
IMAGE_NAME = "buste"
TEXTURE = (2048, 1024)
MASK = (1024, 512)
# Hauteur du buste sous le haut du corps (le col, une fois le visage détaché), m [D].
HAUTEUR = 0.34
# Centre de la carte UV : à cette profondeur sous le col (épaules au-dessus, poitrine dessous) [D].
CENTRE_SOUS_COL = 0.12
FADE_RINGS = 2
# Os jamais pris dans le buste (bras et mains : hors du cadre d'un gros plan).
EXCLUS = ("Arm", "Hand")
# Vue repeinte : de face seulement (une génération par héros) [D].
YAWS = (0,)
JPEG_QUALITY = 90


def view_name(yaw: float) -> str:
    return f"buste_{int(yaw):+d}.png".replace("+", "p").replace("-", "m")


def build_bust(gltf: dict, blob: bytes) -> dict:
    """Haut du corps détaché et déplié, prêt à cuire (déterministe)."""
    node = gltf["nodes"][visage_hd.body_node(gltf)]
    prim = gltf["meshes"][node["mesh"]]["primitives"][0]
    a = prim["attributes"]
    pos = accessor_array(gltf, blob, a["POSITION"]).astype(np.float64)
    nrm = accessor_array(gltf, blob, a["NORMAL"]).astype(np.float64)
    uv0 = accessor_array(gltf, blob, a["TEXCOORD_0"]).astype(np.float32)
    joints = accessor_array(gltf, blob, a["JOINTS_0"]).astype(np.int64)
    weights = accessor_array(gltf, blob, a["WEIGHTS_0"]).astype(np.float32)
    tri = accessor_array(gltf, blob, prim["indices"]).astype(np.int64).reshape(-1, 3)
    names = [gltf["nodes"][j]["name"] for j in gltf["skins"][node["skin"]]["joints"]]
    arms = [i for i, n in enumerate(names) if any(b in n for b in EXCLUS) and "Shoulder" not in n]
    dominant = joints[np.arange(len(joints)), weights.argmax(axis=1)]
    used = np.unique(tri)
    top = float(pos[used, 1].max())
    ok = (pos[:, 1] > top - HAUTEUR) & ~np.isin(dominant, arms)
    sel = ok[tri].all(axis=1)
    if not sel.any():
        raise SystemExit("aucun triangle de buste trouvé")
    corners = uv0[tri[sel]]
    keep_v, local = np.unique(tri[sel], return_inverse=True)
    first, btri = weld(pos[keep_v], local.reshape(-1, 3))
    first = keep_v[first]
    bpos, bnrm = pos[first], nrm[first]
    dense = visage_hd.dense_weights(joints[first], weights[first], len(names))
    fade = np.minimum(ring_distance(btri, len(bpos), boundary_vertices(btri, len(bpos)),
                                    FADE_RINGS) / FADE_RINGS, 1.0)
    center = np.array([(bpos[:, 0].min() + bpos[:, 0].max()) / 2, top - CENTRE_SOUS_COL,
                       (bpos[:, 2].min() + bpos[:, 2].max()) / 2])
    uv, btri, extra = head_uv(bpos, btri, center)
    k = np.concatenate([np.arange(len(bpos)), extra]).astype(np.int64)
    return {"center": center, "prim": prim, "selected": sel, "tri_all": tri, "pos": bpos[k],
            "nrm": bnrm[k], "dense": dense[k], "fade": fade[k], "uv": uv, "tri": btri,
            "corners": corners.astype(np.float32), "material": prim.get("material", 0)}


def write_bust(gltf: dict, blob: bytes, bust: dict, color: np.ndarray) -> tuple[dict, bytes]:
    out = bytearray(blob)
    prim = bust["prim"]
    keep = bust["tri_all"][~bust["selected"]].reshape(-1).astype(np.uint32)
    prim["indices"] = visage_hd._accessor(gltf, out, keep, "SCALAR", 5125, 34963)
    j, w = visage_hd.top4(bust["dense"])
    acc = visage_hd._accessor
    attrs = {"POSITION": acc(gltf, out, bust["pos"].astype(np.float32), "VEC3", 5126, 34962),
             "NORMAL": acc(gltf, out, bust["nrm"].astype(np.float32), "VEC3", 5126, 34962),
             "TEXCOORD_0": acc(gltf, out, bust["uv"], "VEC2", 5126, 34962),
             "JOINTS_0": acc(gltf, out, j, "VEC4", 5123, 34962),
             "WEIGHTS_0": acc(gltf, out, w, "VEC4", 5126, 34962)}
    idx = acc(gltf, out, bust["tri"].reshape(-1).astype(np.uint32), "SCALAR", 5125, 34963)
    buf = io.BytesIO()
    Image.fromarray((np.clip(color, 0, 1) * 255).astype(np.uint8)).save(buf, "JPEG", quality=JPEG_QUALITY)
    gltf["images"].append({"bufferView": visage_hd._append(gltf, out, buf.getvalue()),
                           "mimeType": "image/jpeg", "name": IMAGE_NAME})
    source = gltf["textures"][gltf["materials"][bust["material"]]["pbrMetallicRoughness"]
                              ["baseColorTexture"]["index"]]
    gltf["textures"].append({**source, "source": len(gltf["images"]) - 1})
    material = json.loads(json.dumps(gltf["materials"][bust["material"]]))
    material["name"] = IMAGE_NAME
    material["pbrMetallicRoughness"]["baseColorTexture"] = {"index": len(gltf["textures"]) - 1}
    gltf["materials"].append(material)
    gltf["meshes"].append({"name": IMAGE_NAME, "primitives": [
        {"attributes": attrs, "indices": idx, "material": len(gltf["materials"]) - 1}]})
    body = visage_hd.body_node(gltf)
    gltf["nodes"].append({"name": NODE_NAME, "mesh": len(gltf["meshes"]) - 1,
                          "skin": gltf["nodes"][body]["skin"]})
    new = len(gltf["nodes"]) - 1
    parents = [n for n in gltf["nodes"] if body in n.get("children", [])]
    if parents:
        parents[0]["children"].append(new)
    else:
        for scene in gltf["scenes"]:
            if body in scene["nodes"]:
                scene["nodes"].append(new)
    return gltf, bytes(out)


def write_mask(glb: Path, src_uv: np.ndarray) -> Path | None:
    data = json.loads((ROOT / "data/personnages/peau.json").read_text(encoding="utf-8"))
    entry = data["personnages"].get(glb.stem)
    if not entry:
        return None
    mask = np.asarray(Image.open(ROOT / entry["masque"].replace("res://", "")).convert("RGB"),
                      dtype=np.float32) / 255.0
    full = bilinear(mask, src_uv)
    sampled = np.asarray(Image.fromarray((full * 255).astype(np.uint8)).resize(MASK, Image.BOX),
                         dtype=np.float32) / 255.0
    sampled[..., 2] = 0.0
    path = glb.with_name(glb.stem + "_buste_peau.png")
    Image.fromarray((sampled * 255).astype(np.uint8)).save(path, optimize=True)
    entry["masque_buste"] = "res://" + str(path.resolve().relative_to(ROOT))
    (ROOT / "data/personnages/peau.json").write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return path


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("glb", type=Path)
    parser.add_argument("--vues", type=Path, help="écrit la vue à repeindre et s'arrête")
    parser.add_argument("--repeint", type=Path, help="dossier de la vue repeinte (même nom)")
    args = parser.parse_args()
    from glb_alleger import write_glb  # noqa: PLC0415
    gltf, blob = read_glb(str(args.glb))
    if any(n.get("name") == NODE_NAME for n in gltf["nodes"]):
        raise SystemExit("ce GLB a déjà son buste (repartir du GLB de git)")
    bust = build_bust(gltf, blob)
    texture = visage_hd.original_texture(gltf, blob, bust["material"])
    center, half = view_frame(bust["pos"])
    renders = [(yaw, *render_view(bust["pos"], bust["tri"], bust["corners"], texture, yaw, center, half))
               for yaw in YAWS]
    if args.vues:
        args.vues.mkdir(parents=True, exist_ok=True)
        for yaw, image, _ in renders:
            Image.fromarray((image * 255).astype(np.uint8)).save(args.vues / view_name(yaw))
        print(json.dumps({"vues": str(args.vues), "triangles": len(bust["tri"])}))
        return 0
    painted = []
    if args.repeint:
        visage_hd.view_name = view_name  # mêmes noms de fichiers que --vues
        painted = visage_hd.load_painted(args.repeint, renders)
    color, src_uv, _ = bake(bust["uv"], bust["tri"], bust["pos"], bust["nrm"], bust["corners"],
                            bust["fade"], texture, TEXTURE, painted, center, half, bust["center"])
    gltf, blob = write_bust(gltf, blob, bust, color)
    write_glb(gltf, bytearray(blob), str(args.glb))
    mask = write_mask(args.glb, src_uv)
    print(json.dumps({"glb": str(args.glb), "buste": len(bust["tri"]), "vues_repeintes": len(painted),
                      "masque": str(mask) if mask else None}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
