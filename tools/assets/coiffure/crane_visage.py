"""Visage HD sous un crâne refermé (docs/tech/coiffure.md, `fermer_crane`) : texture repeinte
autour de l'ancienne coiffure et normales lissées à la nuque. Lu par coiffure_hd.py."""
from __future__ import annotations

import io
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
from glb_alleger import accessor_array  # noqa: E402
import bloc  # noqa: E402
import crane  # noqa: E402


def face_skin(gltf: dict, blob: bytes, hair_pos: np.ndarray, r: dict) -> tuple[int, np.ndarray, np.ndarray, np.ndarray]:
    """Texture du visage HD sans les cheveux peints au bord de l'ancienne coiffure (coiffure d'un
    bloc sur un crâne de peau) : triangles du visage à moins de [bord_peint_m] de la coiffure
    Meshy, texels sombres repeints en [crane_peau] ; hors de la face, le noir et les cheveux peints
    sont repeints par la peau voisine, et les normales y sont lissées (facettes de dos). Rend (indice
    de l'image, image, texels repeints, normales du visage)."""
    node = gltf["nodes"][[n.get("name") for n in gltf["nodes"]].index("Visage")]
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
    nrm = accessor_array(gltf, blob, prim["attributes"]["NORMAL"]).astype(np.float64)
    region = dist[tri].min(axis=1) < float(r.get("nuque_loin_m", 0.08))
    lo, hi = float(r.get("face_garde_cos", 0.3)), float(r.get("face_cos", 0.5)) + 0.2
    keep = np.clip((nrm[:, 2] - lo) / (hi - lo), 0.0, 1.0)  # la face garde sa peinture, en fondu
    image = crane.bake_scalp(image, pos, uv, tri, dist, region, float(r.get("nuque_pres_m", 0.04)),
                             float(r.get("nuque_loin_m", 0.08)), float(r.get("nuque_flou_m", 0.015)), keep)
    smooth = (dist < float(r.get("nuque_loin_m", 0.08))) & (nrm[:, 2] < float(r.get("face_cos", 0.5)))
    # Marge des îles d'UV : hors des triangles, la couleur de l'île voisine (sinon les mipmaps
    # mêlent l'ancien fond au bord des îles de la nuque : des facettes vues de loin).
    image = crane.inpaint(image, ~bloc.uv_mask(uv, tri, (image.shape[1], image.shape[0])))
    back = region & (nrm[tri, 2].max(axis=1) < float(r.get("face_cos", 0.5)))
    skin = black | bloc.uv_mask(uv, tri[back], (image.shape[1], image.shape[0]))  # masque : de la peau
    return image_index, image, skin, crane.smooth_normals(pos, nrm, tri, smooth)
