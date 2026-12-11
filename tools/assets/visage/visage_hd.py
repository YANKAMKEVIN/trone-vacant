#!/usr/bin/env python3
"""Visage HD d'un héros (lot B3 « héros de près », docs/tech/visage.md).

Les modèles Meshy portent le visage sur ~600 triangles et ~10 pixels de texture par centimètre :
flou et anguleux en gros plan. Ce script, sans toucher au squelette ni aux animations :
1. détache la tête et le cou du maillage du corps (triangles des os Head et Neck) ;
2. les subdivise deux fois (×16, tessellation de Phong : silhouette arrondie ; arêtes du bord
   droites, raccord exact avec le corps) ;
3. leur donne une carte UV à eux (longitude et élévation vues du centre de la tête) et une
   texture de 2048 × 1024 px (~ 30 px/cm, trois fois l'origine), cuite depuis la texture d'origine, puis depuis les
   vues repeintes si on en donne (`--repeint`), fondues vers l'origine au bord du morceau ;
4. cuit le masque de peau du visage (`<id>_visage_peau.png`, rouge la peau, vert les cheveux)
   et l'inscrit dans data/personnages/peau.json (`masque_visage`).
Le nœud « Visage » suit la même peau (skin) que le corps ; SkinLook lui donne la charte.

Usage :
  visage_hd.py assets/personnages/<id>/<id>.glb --vues DOSSIER   # vues à repeindre, GLB intact
  visage_hd.py assets/personnages/<id>/<id>.glb [--repeint DOSSIER]
Le script refuse un GLB qui a déjà son visage (repartir du GLB de git pour refaire).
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
from cuisson import VIEW_PX, VIEW_YAWS, align_shift, bake, match_tone, render_view, view_frame  # noqa: E402
from glb_alleger import accessor_array, read_glb  # noqa: E402
from maillage import (boundary_vertices, head_frame, head_joints, head_triangles, head_uv,  # noqa: E402
                      ring_distance, subdivide, weld)
from raster import bilinear  # noqa: E402

ROOT = HERE.parents[2]
NODE_NAME = "Visage"
LEVELS = 2
TEXTURE = (2048, 1024)
MASK = (1024, 512)
FADE_RINGS = 3
# Hauteur du menton dans la boîte des sommets de l'os de la tête (0 = bas, 1 = haut) [D].
CHIN_FRACTION = 0.12
JPEG_QUALITY = 90


def view_name(yaw: float) -> str:
    return f"vue_{int(yaw):+d}.png"


def _append(gltf: dict, blob: bytearray, raw: bytes, target: int | None = None) -> int:
    blob.extend(b"\0" * (-len(blob) % 4))
    view = {"buffer": 0, "byteOffset": len(blob), "byteLength": len(raw)}
    if target is not None:
        view["target"] = target
    gltf["bufferViews"].append(view)
    blob.extend(raw)
    return len(gltf["bufferViews"]) - 1


def _accessor(gltf: dict, blob: bytearray, arr: np.ndarray, kind: str, ctype: int, target: int) -> int:
    view = _append(gltf, blob, np.ascontiguousarray(arr).tobytes(), target)
    acc = {"bufferView": view, "componentType": ctype, "count": len(arr), "type": kind}
    if kind == "VEC3" and ctype == 5126:
        acc["min"], acc["max"] = arr.min(axis=0).tolist(), arr.max(axis=0).tolist()
    gltf["accessors"].append(acc)
    return len(gltf["accessors"]) - 1


def body_node(gltf: dict) -> int:
    for i, node in enumerate(gltf["nodes"]):
        if "mesh" in node and "skin" in node and node.get("name") not in ("Coiffure", NODE_NAME):
            return i
    raise SystemExit("aucun maillage riggé dans le GLB")


def original_texture(gltf: dict, blob: bytes, material: int) -> np.ndarray:
    tex = gltf["materials"][material]["pbrMetallicRoughness"]["baseColorTexture"]["index"]
    view = gltf["bufferViews"][gltf["images"][gltf["textures"][tex]["source"]]["bufferView"]]
    start = view.get("byteOffset", 0)
    image = Image.open(io.BytesIO(blob[start:start + view["byteLength"]])).convert("RGB")
    return np.asarray(image, dtype=np.float32) / 255.0


def dense_weights(joints: np.ndarray, weights: np.ndarray, n_joints: int) -> np.ndarray:
    out = np.zeros((len(joints), n_joints), dtype=np.float32)
    for k in range(joints.shape[1]):
        np.add.at(out, (np.arange(len(joints)), joints[:, k].astype(np.int64)), weights[:, k])
    return out


def top4(dense: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    order = np.argsort(-dense, axis=1)[:, :4]
    w = np.take_along_axis(dense, order, axis=1)
    w /= np.maximum(w.sum(axis=1, keepdims=True), 1e-9)
    return order.astype(np.uint16), w.astype(np.float32)


def build_head(gltf: dict, blob: bytes) -> dict:
    """Tête subdivisée et dépliée, prête à cuire (déterministe)."""
    node = gltf["nodes"][body_node(gltf)]
    prim = gltf["meshes"][node["mesh"]]["primitives"][0]
    a = prim["attributes"]
    pos = accessor_array(gltf, blob, a["POSITION"]).astype(np.float64)
    nrm = accessor_array(gltf, blob, a["NORMAL"]).astype(np.float64)
    uv0 = accessor_array(gltf, blob, a["TEXCOORD_0"]).astype(np.float32)
    joints = accessor_array(gltf, blob, a["JOINTS_0"]).astype(np.int64)
    weights = accessor_array(gltf, blob, a["WEIGHTS_0"]).astype(np.float32)
    if gltf["accessors"][a["WEIGHTS_0"]]["componentType"] != 5126:
        weights /= 255.0 if weights.max() > 1.5 else 1.0
    tri = accessor_array(gltf, blob, prim["indices"]).astype(np.int64).reshape(-1, 3)
    names = [gltf["nodes"][j]["name"] for j in gltf["skins"][node["skin"]]["joints"]]
    wanted = head_joints(names)
    sel = head_triangles(tri, joints, weights, wanted)
    if not sel.any():
        raise SystemExit("aucun triangle de tête trouvé")
    corners = uv0[tri[sel]]
    used, local = np.unique(tri[sel], return_inverse=True)
    first, htri = weld(pos[used], local.reshape(-1, 3))
    first = used[first]
    dense = dense_weights(joints[first], weights[first], len(names))
    hpos, hnrm = pos[first], nrm[first]
    locked = boundary_vertices(htri, len(hpos))
    fade = np.minimum(ring_distance(htri, len(hpos), locked, FADE_RINGS) / FADE_RINGS, 1.0)
    attrs = {"w": dense, "fade": fade[:, None]}
    for _ in range(LEVELS):
        hpos, hnrm, attrs, htri, locked, corners = subdivide(hpos, hnrm, attrs, htri, locked, corners)
        hnrm /= np.maximum(np.linalg.norm(hnrm, axis=1, keepdims=True), 1e-9)
    is_head = np.isin(np.argmax(dense, axis=1), [i for i in wanted if names[i].endswith("Head")])
    head_pos = pos[first][is_head] if is_head.any() else pos[first]
    center, _ = head_frame(hpos, head_pos)
    lo, hi = head_pos[:, 1].min(), head_pos[:, 1].max()
    uv, htri, extra = head_uv(hpos, htri, center)
    keep = np.concatenate([np.arange(len(hpos)), extra]).astype(np.int64)
    return {"center": center, "chin": float(lo + CHIN_FRACTION * (hi - lo)), "prim": prim, "selected": sel, "tri_all": tri, "pos": hpos[keep], "nrm": hnrm[keep],
            "dense": attrs["w"][keep], "fade": attrs["fade"][keep, 0], "uv": uv, "tri": htri,
            "corners": corners.astype(np.float32), "material": prim.get("material", 0)}


def views_of(head: dict, texture: np.ndarray) -> list[tuple[float, np.ndarray, np.ndarray]]:
    center, half = view_frame(head["pos"])
    return [(yaw, *render_view(head["pos"], head["tri"], head["corners"], texture, yaw, center, half))
            for yaw in VIEW_YAWS]


def load_painted(folder: Path, renders: list) -> list:
    """Vues repeintes de [folder], recalées et ramenées sur la teinte du rendu d'origine."""
    out = []
    for yaw, image, zbuf in renders:
        path = folder / view_name(yaw)
        if not path.exists():
            continue
        painted = Image.open(path).convert("RGB").resize((VIEW_PX, VIEW_PX), Image.LANCZOS)
        p = np.asarray(painted, dtype=np.float32) / 255.0
        dy, dx = align_shift(p, image)
        p = np.roll(np.roll(p, dy, axis=0), dx, axis=1)
        p = match_tone(p, image, np.isfinite(zbuf))
        out.append((yaw, p, zbuf))
        print(json.dumps({"vue": path.name, "decalage": [dy, dx]}))
    return out


def write_head(gltf: dict, blob: bytes, head: dict, color: np.ndarray) -> tuple[dict, bytes]:
    out = bytearray(blob)
    prim = head["prim"]
    keep = head["tri_all"][~head["selected"]].reshape(-1).astype(np.uint32)
    prim["indices"] = _accessor(gltf, out, keep, "SCALAR", 5125, 34963)
    j, w = top4(head["dense"])
    attrs = {"POSITION": _accessor(gltf, out, head["pos"].astype(np.float32), "VEC3", 5126, 34962),
             "NORMAL": _accessor(gltf, out, head["nrm"].astype(np.float32), "VEC3", 5126, 34962),
             "TEXCOORD_0": _accessor(gltf, out, head["uv"], "VEC2", 5126, 34962),
             "JOINTS_0": _accessor(gltf, out, j, "VEC4", 5123, 34962),
             "WEIGHTS_0": _accessor(gltf, out, w, "VEC4", 5126, 34962)}
    idx = _accessor(gltf, out, head["tri"].reshape(-1).astype(np.uint32), "SCALAR", 5125, 34963)
    buf = io.BytesIO()
    Image.fromarray((np.clip(color, 0, 1) * 255).astype(np.uint8)).save(buf, "JPEG", quality=JPEG_QUALITY)
    gltf["images"].append({"bufferView": _append(gltf, out, buf.getvalue()), "mimeType": "image/jpeg",
                           "name": "visage"})
    source = gltf["textures"][gltf["materials"][head["material"]]["pbrMetallicRoughness"]
                              ["baseColorTexture"]["index"]]
    gltf["textures"].append({**source, "source": len(gltf["images"]) - 1})
    material = json.loads(json.dumps(gltf["materials"][head["material"]]))
    material["name"] = "visage"
    material["pbrMetallicRoughness"]["baseColorTexture"] = {"index": len(gltf["textures"]) - 1}
    gltf["materials"].append(material)
    gltf["meshes"].append({"name": "visage", "primitives": [
        {"attributes": attrs, "indices": idx, "material": len(gltf["materials"]) - 1}]})
    body = body_node(gltf)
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


def write_mask(glb: Path, src_uv: np.ndarray, covered: np.ndarray) -> Path | None:
    data = json.loads((ROOT / "data/personnages/peau.json").read_text(encoding="utf-8"))
    entry = data["personnages"].get(glb.stem)
    if not entry:
        return None
    mask = np.asarray(Image.open(ROOT / entry["masque"].replace("res://", "")).convert("RGB"),
                      dtype=np.float32) / 255.0
    full = bilinear(mask, src_uv)  # au texel près : un UV moyenné entre deux îles tomberait à côté
    sampled = np.asarray(Image.fromarray((full * 255).astype(np.uint8)).resize(MASK, Image.BOX),
                         dtype=np.float32) / 255.0
    sampled[..., 2] = 0.0
    path = glb.with_name(glb.stem + "_visage_peau.png")
    Image.fromarray((sampled * 255).astype(np.uint8)).save(path, optimize=True)
    entry["masque_visage"] = "res://" + str(path.resolve().relative_to(ROOT))
    (ROOT / "data/personnages/peau.json").write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return path


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("glb", type=Path)
    parser.add_argument("--vues", type=Path, help="écrit les vues à repeindre et s'arrête")
    parser.add_argument("--repeint", type=Path, help="dossier des vues repeintes (mêmes noms)")
    args = parser.parse_args()
    from glb_alleger import write_glb  # noqa: PLC0415
    gltf, blob = read_glb(str(args.glb))
    if any(n.get("name") == NODE_NAME for n in gltf["nodes"]):
        raise SystemExit("ce GLB a déjà son visage (repartir du GLB de git)")
    head = build_head(gltf, blob)
    texture = original_texture(gltf, blob, head["material"])
    renders = views_of(head, texture)
    if args.vues:
        args.vues.mkdir(parents=True, exist_ok=True)
        for yaw, image, _ in renders:
            Image.fromarray((image * 255).astype(np.uint8)).save(args.vues / view_name(yaw))
        print(json.dumps({"vues": str(args.vues), "triangles": len(head["tri"])}))
        return 0
    painted = load_painted(args.repeint, renders) if args.repeint else []
    center, half = view_frame(head["pos"])
    color, src_uv, covered = bake(head["uv"], head["tri"], head["pos"], head["nrm"], head["corners"],
                                  head["fade"], texture, TEXTURE, painted, center, half,
                                  head["center"], head["chin"])
    gltf, blob = write_head(gltf, blob, head, color)
    write_glb(gltf, bytearray(blob), str(args.glb))
    mask = write_mask(args.glb, src_uv, covered)
    print(json.dumps({"glb": str(args.glb), "visage": len(head["tri"]), "vues_repeintes": len(painted),
                      "masque": str(mask) if mask else None}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
