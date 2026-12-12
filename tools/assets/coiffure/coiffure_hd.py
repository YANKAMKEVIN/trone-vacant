#!/usr/bin/env python3
"""Coiffure HD d'un héros (lot B3 suite, docs/tech/coiffure.md) : mèches modélisées, sans crédit.

La coiffure Meshy détachée par coiffure_a_part.py (nœud « Coiffure ») est grossière de près :
boules de pâte, reflets peints. Cet outil la remplace par une vraie coiffure du même type et du
même volume : un dessous ras (la coiffure Meshy rabattue sur le crâne du visage HD) et des mèches
en tubes (vanilles torsadées, locks, tresses ou boucles ras, styles.py), chacune avec sa texture peinte
par le calcul (texture.py). Le nœud garde son nom et sa peau (mêmes os) ; chaque anneau d'une
mèche prend les poids de peau du point le plus proche de la coiffure d'origine, lissés le long
de la mèche. Réglages : data/personnages/coiffures.json.

Usage : tools/assets/coiffure/coiffure_hd.py <id> [--source GLB] [--sortie GLB]
  --source : GLB d'entrée qui a encore sa coiffure Meshy (défaut : celui du jeu) ; l'outil refuse
  un GLB dont la coiffure est déjà HD (relancer depuis la version git : git show REV:chemin).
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
ROOT = HERE.parents[2]
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
from coiffure_a_part import write_glb  # noqa: E402
from glb_alleger import accessor_array, read_glb  # noqa: E402
import cartes  # noqa: E402
import crane  # noqa: E402
import bloc  # noqa: E402
import meches  # noqa: E402
import styles  # noqa: E402
import texture  # noqa: E402
from tete import Tete, nearest  # noqa: E402

DATA = ROOT / "data" / "personnages" / "coiffures.json"
NODE = "Coiffure"
MESH = "coiffure"
IMAGES = ("coiffure", "coiffure_ras")
SCALP = "crane_peau"  # crâne en peau sous une coiffure d'un bloc (SkinLook.SCALP_MATERIAL)
CARDS = "coiffure_cartes"  # image et matériau des mèches plates (SkinLook.HAIR_CARDS_MATERIAL)
JPEG_QUALITY = 90


def reglages() -> dict:
    return json.loads(DATA.read_text(encoding="utf-8"))


def _mesh(gltf: dict, blob: bytes, node: dict) -> dict:
    prim = gltf["meshes"][node["mesh"]]["primitives"][0]
    a = prim["attributes"]
    out = {k.lower(): accessor_array(gltf, blob, a[n]) for k, n in
           (("POS", "POSITION"), ("NRM", "NORMAL"), ("J", "JOINTS_0"), ("W", "WEIGHTS_0"))}
    out["pos"] = out["pos"].astype(np.float64)
    out["nrm"] = out["nrm"].astype(np.float64)
    out["w"] = out["w"].astype(np.float32)
    out["tri"] = accessor_array(gltf, blob, prim["indices"]).astype(np.int64).reshape(-1, 3)
    out["material"] = prim.get("material", 0)
    return out


def find(gltf: dict, name: str) -> int:
    for i, n in enumerate(gltf["nodes"]):
        if n.get("name") == name and "mesh" in n:
            return i
    raise SystemExit(f"nœud « {name} » absent du GLB")


def body_index(gltf: dict) -> int:
    for i, n in enumerate(gltf["nodes"]):
        if "mesh" in n and "skin" in n and n.get("name") not in (NODE, "Visage"):
            return i
    raise SystemExit("aucun corps riggé")


def dense(j: np.ndarray, w: np.ndarray, n: int) -> np.ndarray:
    out = np.zeros((len(j), n), dtype=np.float32)
    for k in range(j.shape[1]):
        np.add.at(out, (np.arange(len(j)), j[:, k].astype(np.int64)), w[:, k])
    return out


def top4(d: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    order = np.argsort(-d, axis=1)[:, :4]
    w = np.take_along_axis(d, order, axis=1)
    w /= np.maximum(w.sum(axis=1, keepdims=True), 1e-9)
    return order.astype(np.uint16), w.astype(np.float32)


def build(gltf: dict, blob: bytes, r: dict) -> dict:
    """Maillages de la coiffure HD (mèches et dessous) avec leurs poids, et leurs textures."""
    hair_node = gltf["nodes"][find(gltf, NODE)]
    if hair_node.get("extras", {}).get("coiffure_hd"):
        raise SystemExit("cette coiffure est déjà HD : repartir du GLB d'origine (--source)")
    hair = _mesh(gltf, blob, hair_node)
    face = _mesh(gltf, blob, gltf["nodes"][find(gltf, "Visage")])
    body = _mesh(gltf, blob, gltf["nodes"][body_index(gltf)])
    n_joints = len(gltf["skins"][hair_node["skin"]]["joints"])
    tete = Tete(face["pos"], hair["pos"], float(r.get("crane_marge_haut_m", 0.02)))
    near_head = np.linalg.norm(hair["pos"] - tete.center, axis=1) < float(r.get("tete_max_m", 0.2))
    tri = hair["tri"][near_head[hair["tri"]].all(axis=1)]
    rng = np.random.default_rng(int(r.get("graine", 1)))
    style = r["style"]
    if style == "vanilles":
        lines = styles.vanilles(tete, hair["pos"], tri, r, rng)
    elif style == "locks":  # [couches] : autres couches de locks (réglages qui changent)
        lines = [ln for c in [{}] + list(r.get("couches", []))
                 for ln in styles.locks(tete, hair["pos"], tri, {**r, **c}, rng)]
    elif style == "tresses":
        upper = body["pos"][:, 1] > tete.center[1] - 0.7
        lines = styles.tresses(tete, hair["pos"], tri, r, rng, body["pos"][upper], body["nrm"][upper])
    elif style == "ras":
        lines = styles.ras(tete, hair["pos"], tri, r, rng)
    elif style == "maillage":  # coiffure modélisée d'un bloc (bloc.py)
        lines = []
    else:
        raise SystemExit(f"style inconnu : {style}")
    # Poids de peau : coiffure d'origine, visage et (tresses) haut du corps.
    ref_pos = np.vstack([hair["pos"], face["pos"], body["pos"]])
    ref_w = np.vstack([dense(hair["j"], hair["w"], n_joints), dense(face["j"], face["w"], n_joints),
                       dense(body["j"], body["w"], n_joints)])
    if style != "tresses":
        ref_pos, ref_w = ref_pos[:len(hair["pos"]) + len(face["pos"])], ref_w[:len(hair["pos"]) + len(face["pos"])]
    parts = []
    flat_cards = bool(r.get("cartes", False))
    variantes = int(r.get("variantes", 8))
    for n, (pts, rad) in enumerate(lines):
        if flat_cards:  # mèches plates peintes : rad (×2 × largeur) donne la largeur du ruban
            tube = cartes.carte(pts, rad * 2.0 * float(r.get("largeur", 1.0)), tete.center,
                                int(rng.integers(0, variantes)), variantes)
        else:
            tube = meches.tube(pts, rad, int(r.get("cotes", 6)), int(r.get("torons", 0)),
                               float(r.get("relief", 0.0)), v_par_metre=float(r.get("v_par_metre", meches.V_PAR_METRE)))
        w = ref_w[nearest(pts, ref_pos)]
        if len(w) > 2:  # lissé le long de la mèche, racine gardée
            w[1:-1] = (w[:-2] + w[1:-1] + w[2:]) / 3.0
        tube["w"] = w[tube.pop("ring")]
        parts.append(tube)
    if style == "maillage":
        strands, tex_block = bloc.build(tete, r, ROOT)
        strands["w"] = ref_w[nearest(strands["pos"], ref_pos)]
    else:
        strands = meches.merge(parts)
    cap_pos, cap_nrm, cap_dir, flat = styles.cap(tete, hair["pos"], hair["nrm"], tri, r)
    cap_uv = cap_uvs(cap_dir, float(r.get("dessous_tuiles", 10.0)))
    cap_mesh = {"pos": cap_pos, "nrm": cap_nrm, "uv": cap_uv,
                "tri": np.arange(len(flat)).reshape(-1, 3),
                "w": dense(hair["j"][flat], hair["w"][flat], n_joints)}
    torons = int(r.get("torons", 0))
    if style == "maillage":
        tex = tex_block
    elif flat_cards:
        tex = cartes.texture(r["couleur"], r["reflet"], variantes, int(r.get("texture_px", 1024)))
    else:
        tex = texture.meches(r["couleur"], r["reflet"], torons)
    face_material, cap_top = None, None
    if r.get("fermer_crane"):  # coiffure d'un bloc : le dessous devient de la peau (crane.py)
        face_uv, face_material = _face_uv(gltf, blob)
        cap_mesh["uv"] = crane.skin_uv(cap_mesh["pos"], face["pos"], face_uv, hair["pos"],
                                       float(r.get("crane_peau_m", 0.02)))
        cap_mesh = crane.match_normals(cap_mesh, face["pos"], face["nrm"], float(r.get("normale_m", 0.03)))
        cap_mesh = crane.borrow_uv(cap_mesh, face["pos"], face_uv, float(r.get("uv_visage_m", 0.02)), 0.05)
        tex_cap = None
        y = strands["pos"][:, 1]
        line = y.min() + (y.max() - y.min()) * float(r.get("cuir_au_dessus", r.get("opaque_au_dessus", 0.5)))
        cap_mesh, cap_top = crane.split_top(cap_mesh, line)
        cap_top["uv"] = np.repeat(crane.opaque_dark_uv(tex)[None], len(cap_top["pos"]), axis=0)
    else:
        tex_cap = texture.ras(r.get("dessous", r["couleur"]), r.get("dessous_reflet", r["reflet"]))
    return {"strands": strands, "cap": cap_mesh, "textures": (tex, tex_cap),
            "material": hair["material"], "count": len(lines) or 1, "cartes": flat_cards,
            "face_material": face_material, "cap_top": cap_top,
            "face": face_skin(gltf, blob, hair["pos"], r) if r.get("fermer_crane") else None}


def _face_uv(gltf: dict, blob: bytes) -> tuple[np.ndarray, int]:
    prim = gltf["meshes"][gltf["nodes"][find(gltf, "Visage")]["mesh"]]["primitives"][0]
    return accessor_array(gltf, blob, prim["attributes"]["TEXCOORD_0"]), prim.get("material", 0)


def face_skin(gltf: dict, blob: bytes, hair_pos: np.ndarray, r: dict) -> tuple[int, np.ndarray, np.ndarray]:
    """Texture du visage HD sans les cheveux peints au bord de l'ancienne coiffure (coiffure d'un
    bloc sur un crâne de peau) : triangles du visage à moins de [bord_peint_m] de la coiffure
    Meshy, texels sombres repeints en [crane_peau] ; hors de la face, le noir et les cheveux peints
    sont repeints par la peau voisine. Rend (indice de l'image, image, texels repeints)."""
    node = gltf["nodes"][find(gltf, "Visage")]
    prim = gltf["meshes"][node["mesh"]]["primitives"][0]
    pos = accessor_array(gltf, blob, prim["attributes"]["POSITION"]).astype(np.float64)
    uv = accessor_array(gltf, blob, prim["attributes"]["TEXCOORD_0"]).astype(np.float64)
    tri = accessor_array(gltf, blob, prim["indices"]).astype(np.int64).reshape(-1, 3)
    image_index = gltf["textures"][gltf["materials"][prim.get("material", 0)]["pbrMetallicRoughness"]
                                   ["baseColorTexture"]["index"]]["source"]
    v = gltf["bufferViews"][gltf["images"][image_index]["bufferView"]]
    raw = blob[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]
    image = np.asarray(Image.open(io.BytesIO(raw)).convert("RGB"), dtype=np.float64) / 255.0
    from tete import nearest_distance
    near = nearest_distance(pos, hair_pos) < float(r.get("bord_peint_m", 0.015))
    mask = bloc.uv_mask(uv, tri[near[tri].any(axis=1)], (image.shape[1], image.shape[0]))
    image = bloc.skin_over_painted_hair(image, mask, r["crane_peau"], float(r.get("sombre", 0.7)))
    d = nearest_distance(pos, hair_pos)[tri].min(axis=1)  # barbe et cou : loin de la coiffure
    face = crane.face_triangles(pos, tri, d > float(r.get("noir_m", 0.06)), float(r.get("face_cos", 0.5)),
                                float(r.get("nuque_cos", -0.2)))
    black = crane.off_face_dark(image, uv, tri, face, r["crane_peau"], float(r.get("sombre_nuque", 0.8)),
                                int(r.get("noir_marge_px", 4)))
    image = crane.inpaint(image, black)
    dist = nearest_distance(pos, hair_pos)
    region = ~crane.face_triangles(pos, tri, np.zeros(len(tri), bool), float(r.get("face_cos", 0.5)), 1.0)
    region &= dist[tri].min(axis=1) < float(r.get("nuque_loin_m", 0.08))
    image = crane.bake_scalp(image, pos, uv, tri, dist, region, float(r.get("nuque_pres_m", 0.04)),
                             float(r.get("nuque_loin_m", 0.08)), float(r.get("nuque_flou_m", 0.015)))
    return image_index, image, black


def cap_uvs(dirs: np.ndarray, tiles: float) -> np.ndarray:
    """UV du dessous : longitude et élévation × [tiles] (texture qui se répète). Un triangle à
    cheval sur la couture de derrière est recousu (u + tiles) ; [tiles] est entier."""
    lon = np.arctan2(dirs[:, 0], dirs[:, 2]) / (2.0 * np.pi) + 0.5
    lat = np.arcsin(np.clip(dirs[:, 1], -1, 1)) / np.pi + 0.5
    uv = np.stack([lon * tiles, lat * tiles * 0.5], axis=1).reshape(-1, 3, 2)
    span = uv[..., 0].max(axis=1) - uv[..., 0].min(axis=1)
    wrap = span > tiles / 2
    low = uv[..., 0] < tiles / 2
    uv[..., 0] += np.where(wrap[:, None] & low, tiles, 0.0)
    return uv.reshape(-1, 2).astype(np.float32)


def _view(gltf: dict, out: bytearray, raw: bytes, target: int | None = None) -> int:
    out.extend(b"\0" * (-len(out) % 4))
    view = {"buffer": 0, "byteOffset": len(out), "byteLength": len(raw)}
    if target is not None:
        view["target"] = target
    gltf["bufferViews"].append(view)
    out.extend(raw)
    return len(gltf["bufferViews"]) - 1


def _acc(gltf: dict, out: bytearray, arr: np.ndarray, kind: str, ctype: int, target: int) -> int:
    view = _view(gltf, out, np.ascontiguousarray(arr).tobytes(), target)
    acc = {"bufferView": view, "componentType": ctype, "count": len(arr), "type": kind}
    if kind == "VEC3":
        acc["min"], acc["max"] = arr.min(axis=0).tolist(), arr.max(axis=0).tolist()
    gltf["accessors"].append(acc)
    return len(gltf["accessors"]) - 1


def _primitive(gltf: dict, out: bytearray, m: dict, material: int) -> dict:
    j, w = top4(m["w"])
    attrs = {"POSITION": _acc(gltf, out, m["pos"].astype(np.float32), "VEC3", 5126, 34962),
             "NORMAL": _acc(gltf, out, meches.unit(m["nrm"]).astype(np.float32), "VEC3", 5126, 34962),
             "TEXCOORD_0": _acc(gltf, out, m["uv"].astype(np.float32), "VEC2", 5126, 34962),
             "JOINTS_0": _acc(gltf, out, j, "VEC4", 5123, 34962),
             "WEIGHTS_0": _acc(gltf, out, w, "VEC4", 5126, 34962)}
    idx = _acc(gltf, out, m["tri"].reshape(-1).astype(np.uint32), "SCALAR", 5125, 34963)
    return {"attributes": attrs, "indices": idx, "material": material}


def _material(gltf: dict, out: bytearray, image: np.ndarray, name: str, base: int) -> int:
    buf = io.BytesIO()
    pixels = Image.fromarray((np.clip(image, 0, 1) * 255).astype(np.uint8))
    alpha = image.shape[-1] == 4  # mèches plates : PNG avec transparence, découpée, deux faces
    pixels.save(buf, "PNG", optimize=True) if alpha else pixels.save(buf, "JPEG", quality=JPEG_QUALITY)
    gltf["images"].append({"bufferView": _view(gltf, out, buf.getvalue()),
                           "mimeType": "image/png" if alpha else "image/jpeg", "name": name})
    gltf.setdefault("samplers", []).append({"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497})
    gltf["textures"].append({"source": len(gltf["images"]) - 1, "sampler": len(gltf["samplers"]) - 1})
    material = json.loads(json.dumps(gltf["materials"][base]))
    material["name"] = name
    material["pbrMetallicRoughness"]["baseColorTexture"] = {"index": len(gltf["textures"]) - 1}
    if alpha:
        material.update({"alphaMode": "MASK", "alphaCutoff": 0.5, "doubleSided": True})
    gltf["materials"].append(material)
    return len(gltf["materials"]) - 1


def write(gltf: dict, blob: bytes, built: dict, style: str) -> tuple[dict, bytes]:
    out = bytearray(blob)
    node = gltf["nodes"][find(gltf, NODE)]
    tex, tex_cap = built["textures"]
    m_strands = _material(gltf, out, tex, CARDS if tex.shape[-1] == 4 else IMAGES[0], built["material"])
    if built.get("face_material") is not None:  # crâne de peau : le matériau du visage, renommé
        gltf["materials"].append({**json.loads(json.dumps(gltf["materials"][built["face_material"]])), "name": SCALP})
        m_cap = len(gltf["materials"]) - 1
    else:
        m_cap = _material(gltf, out, tex_cap, IMAGES[1], built["material"])
    prims = [_primitive(gltf, out, built["cap"], m_cap), _primitive(gltf, out, built["strands"], m_strands)]
    if built.get("cap_top") is not None and len(built["cap_top"]["tri"]):  # cuir chevelu sombre
        prims.append(_primitive(gltf, out, built["cap_top"], m_strands))
    if built.get("face"):  # visage repeint sans les cheveux peints du bord (face_skin)
        index, image, _ = built["face"]
        buf = io.BytesIO()
        Image.fromarray((np.clip(image, 0, 1) * 255).astype(np.uint8)).save(buf, "JPEG", quality=JPEG_QUALITY)
        gltf["images"][index] = {**gltf["images"][index], "bufferView": _view(gltf, out, buf.getvalue()),
                                 "mimeType": "image/jpeg"}
    gltf["meshes"][node["mesh"]] = {"name": MESH, "primitives": prims}
    node["extras"] = {"coiffure_hd": style}
    return compact(gltf, bytes(out))


def compact(gltf: dict, blob: bytes) -> tuple[dict, bytes]:
    """Retire les données que plus rien ne lit (accesseurs, vues, images, matériaux orphelins)."""
    used_mat = {p.get("material", 0) for m in gltf["meshes"] for p in m["primitives"]}
    remap_mat = {old: new for new, old in enumerate(sorted(used_mat))}
    gltf["materials"] = [gltf["materials"][i] for i in sorted(used_mat)]
    for m in gltf["meshes"]:
        for p in m["primitives"]:
            p["material"] = remap_mat[p.get("material", 0)]
    used_tex = sorted({mat["pbrMetallicRoughness"]["baseColorTexture"]["index"] for mat in gltf["materials"]
                       if "baseColorTexture" in mat.get("pbrMetallicRoughness", {})})
    remap_tex = {old: new for new, old in enumerate(used_tex)}
    gltf["textures"] = [gltf["textures"][i] for i in used_tex]
    for mat in gltf["materials"]:
        pbr = mat.get("pbrMetallicRoughness", {})
        if "baseColorTexture" in pbr:
            pbr["baseColorTexture"]["index"] = remap_tex[pbr["baseColorTexture"]["index"]]
    used_img = sorted({t["source"] for t in gltf["textures"]})
    remap_img = {old: new for new, old in enumerate(used_img)}
    gltf["images"] = [gltf["images"][i] for i in used_img]
    for t in gltf["textures"]:
        t["source"] = remap_img[t["source"]]
    acc_used: set[int] = set()
    for m in gltf["meshes"]:
        for p in m["primitives"]:
            acc_used.update(p["attributes"].values())
            acc_used.add(p["indices"])
    for s in gltf.get("skins", []):
        if "inverseBindMatrices" in s:
            acc_used.add(s["inverseBindMatrices"])
    for a in gltf.get("animations", []):
        for smp in a["samplers"]:
            acc_used.update((smp["input"], smp["output"]))
    remap_acc = {old: new for new, old in enumerate(sorted(acc_used))}
    gltf["accessors"] = [gltf["accessors"][i] for i in sorted(acc_used)]

    def fix(i: int) -> int:
        return remap_acc[i]
    for m in gltf["meshes"]:
        for p in m["primitives"]:
            p["attributes"] = {k: fix(v) for k, v in p["attributes"].items()}
            p["indices"] = fix(p["indices"])
    for s in gltf.get("skins", []):
        if "inverseBindMatrices" in s:
            s["inverseBindMatrices"] = fix(s["inverseBindMatrices"])
    for a in gltf.get("animations", []):
        for smp in a["samplers"]:
            smp["input"], smp["output"] = fix(smp["input"]), fix(smp["output"])
    views = sorted({a["bufferView"] for a in gltf["accessors"] if "bufferView" in a}
                   | {im["bufferView"] for im in gltf["images"] if "bufferView" in im})
    new_blob = bytearray()
    remap_view = {}
    new_views = []
    for old in views:
        v = dict(gltf["bufferViews"][old])
        start = v.get("byteOffset", 0)
        data = blob[start:start + v["byteLength"]]
        new_blob.extend(b"\0" * (-len(new_blob) % 4))
        v["byteOffset"] = len(new_blob)
        new_blob.extend(data)
        remap_view[old] = len(new_views)
        new_views.append(v)
    gltf["bufferViews"] = new_views
    for a in gltf["accessors"]:
        if "bufferView" in a:
            a["bufferView"] = remap_view[a["bufferView"]]
    for im in gltf["images"]:
        if "bufferView" in im:
            im["bufferView"] = remap_view[im["bufferView"]]
    return gltf, bytes(new_blob)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("id")
    parser.add_argument("--source")
    parser.add_argument("--sortie")
    args = parser.parse_args()
    r = reglages().get(args.id)
    if r is None:
        raise SystemExit(f"{args.id} absent de {DATA}")
    game = ROOT / "assets" / "personnages" / args.id / f"{args.id}.glb"
    gltf, blob = read_glb(str(args.source or game))
    built = build(gltf, blob, r)
    gltf, blob = write(gltf, blob, built, r["style"])
    write_glb(str(args.sortie or game), gltf, blob)
    if built.get("face") and not args.sortie:  # masque de peau du visage : plus de cheveux peints
        mask_path = game.with_name(f"{args.id}_visage_peau.png")
        mask = np.asarray(Image.open(mask_path).convert("RGB"), dtype=np.float64) / 255.0
        Image.fromarray((crane.skin_mask(mask, built["face"][2]) * 255).astype(np.uint8)).save(mask_path)
    print(json.dumps({"id": args.id, "meches": built["count"],
                      "triangles_meches": int(len(built["strands"]["tri"])),
                      "triangles_dessous": int(len(built["cap"]["tri"]))}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
