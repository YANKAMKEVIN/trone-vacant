#!/usr/bin/env python3
"""Cheveux courts crépus d'un corps d'un seul tenant (Kamé enfant, docs/tech/coiffure.md), sans génération.

Les boucles sculptées dans le corps ressemblaient à de la pâte à modeler, avec des reflets clairs peints.
Une coque fermée à petites touffes serrées, sombre et mate, prend leur place : même silhouette, lissée ;
les grosses boucles sont retirées dessous et la peinture de cheveux qui reste au bord est assombrie.

Usage : python3 tools/assets/coiffure/boucles.py <id> --source GLB_AVANT --masque MASQUE_AVANT
puis l'allègement : node tools/assets/simplifie_permissif.mjs GLB GLB --parts=<maillage>:<part>,… (docs/tech/coiffure.md)
(réglages : data/personnages/boucles.json)"""
from __future__ import annotations

import argparse
import io
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
sys.path[:0] = [str(HERE), str(HERE.parent), str(HERE.parent / "visage")]
import coiffure_hd as hd  # noqa: E402
import texture  # noqa: E402
from coiffure_a_part import write_glb  # noqa: E402
from couronne import angles, bosses, carte_rayons, doux, geodesique, lire, lisser, marge, normales  # noqa: E402
from glb_alleger import accessor_array, read_glb  # noqa: E402
from meches import unit  # noqa: E402
from raster import interpolate, rasterize  # noqa: E402
from retouche_visage import LUMA, flou  # noqa: E402
from tete import nearest  # noqa: E402

CLES = ("pos", "nrm", "uv", "w", "tri")


def lire_corps(gltf: dict, blob: bytes, noeud: dict) -> dict:
    prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
    out = hd._mesh(gltf, blob, noeud)
    out["uv"] = accessor_array(gltf, blob, prim["attributes"]["TEXCOORD_0"]).astype(float)
    out["w"] = hd.dense(out["j"], out["w"], len(gltf["skins"][noeud["skin"]]["joints"]))
    return out


def lisiere(d: np.ndarray, r: dict) -> np.ndarray:
    """Dans les cheveux (1), dehors (-1) : au-dessus de la ligne « lisiere » (longitude, élévation), à
    peine ondulée ; zéro sur la ligne."""
    onde = 1.1 * np.sin(31 * d[:, 0] + 11 * d[:, 1]) + 0.8 * np.sin(47 * d[:, 1] - 37 * d[:, 0] + 20 * d[:, 2])
    return np.clip((marge(d, r["lisiere"]) + onde * float(r.get("onde", 1))) / float(r["fondu_deg"]), -1, 1)


def souder(piece: dict) -> dict:
    """Sommets utiles seulement, les identiques partagés (fichier deux fois plus léger)."""
    plat = piece["tri"].reshape(-1)
    tout = np.concatenate([np.round(piece[c][plat], 5) for c in CLES[:4]], 1)
    _, premier, local = np.unique(tout, axis=0, return_index=True, return_inverse=True)
    return {**{c: piece[c][plat[premier]] for c in CLES[:4]}, "tri": local.reshape(-1, 3)}


def crane(corps: dict, r: dict, d: np.ndarray, lisse: np.ndarray, sommets: np.ndarray) -> dict:
    """Crâne grossier, caché sous la coque : la tête du corps reste fermée et garde sa hauteur."""
    centre = np.array(r["centre"])
    dirs, tri = geodesique(int(r["crane_finesse"]))
    tri = tri[(lisiere(dirs, r)[tri] > 0.3).all(1)]
    utile, local = np.unique(tri, return_inverse=True)
    dirs = dirs[utile]
    pos = centre + dirs * (lisse[nearest(dirs, d)] - float(r["rentre_m"]))[:, None]
    vus = np.flatnonzero(sommets > 0)
    return {"pos": pos, "nrm": dirs, "uv": np.repeat(corps["uv"][[sommets.argmax()]], len(pos), 0),
            "w": corps["w"][vus][nearest(pos, corps["pos"][vus])], "tri": local.reshape(-1, 3)}


def coque(corps: dict, r: dict) -> tuple[dict, np.ndarray, np.ndarray, dict]:
    """(coque de cheveux, centre, part de cheveux de chaque sommet du corps autour de la tête, crâne caché)."""
    centre = np.array(r["centre"])
    tete = (corps["pos"][:, 1] > r["bas_y"]) & (np.linalg.norm(corps["pos"] - centre, axis=1) < r["portee_m"])
    pris = tete[corps["tri"]].all(1)
    d, tri = geodesique(int(r["finesse"]))
    dehors = lire(carte_rayons(corps["pos"], corps["tri"][pris], centre), d)
    vus = np.flatnonzero(tete)
    lon, elev = angles(d)
    dans = lisiere(d, r)
    lisse = lisser(dehors, tri, doux(dans, -0.3, 0.6) * 0.9, int(r["passes"]))
    garde = (dans[tri] > -0.35).any(1) & (dehors[tri] > 0).all(1)
    utile, local = np.unique(tri[garde], return_inverse=True)
    local = local.reshape(-1, 3)
    base = centre + d[utile] * lisse[utile][:, None]
    monte = doux(dans[utile], -0.15, 0.55)
    relief = bosses(base, float(r["touffe_m"]), np.random.default_rng(int(r["graine"])))
    relief = relief * doux(dans[utile], 0.2, 1.0)  # le bord reste lisse : aucune dent au front
    haut = -0.004 + monte * (0.004 + float(r["epaisseur_m"]) + float(r["relief_m"]) * relief)
    pos = base + d[utile] * haut[:, None]
    nrm = unit(normales(pos, local) * 0.75 + d[utile] * 0.25)
    plat = local.reshape(-1)
    u = (lon[utile][plat] / 360 + 0.5).reshape(-1, 3)
    u = np.where((np.ptp(u, 1) > 0.5)[:, None] & (u < 0.5), u + 1, u) * r["tuiles"]
    uv = np.stack([u.reshape(-1), (elev[utile][plat] / 180 + 0.5) * r["tuiles"] * 0.5], 1)
    w = corps["w"][vus][nearest(pos, corps["pos"][vus])]
    sommets = np.full(len(corps["pos"]), -1.0)
    sommets[vus] = lisiere(unit(corps["pos"][vus] - centre), r)
    return ({"pos": pos[plat], "nrm": nrm[plat], "uv": uv, "w": w[plat],
             "tri": np.arange(len(plat)).reshape(-1, 3)}, centre, sommets, crane(corps, r, d, lisse, sommets))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("id")
    parser.add_argument("--source", required=True)
    parser.add_argument("--masque", required=True)
    args = parser.parse_args()
    r = json.loads((ROOT / "data/personnages/boucles.json").read_text(encoding="utf-8"))["tetes"][args.id]
    gltf, blob = read_glb(args.source)
    if any(n.get("name") == hd.NODE for n in gltf["nodes"]):
        raise SystemExit("ce GLB porte déjà une coiffure à part : repartir du GLB d'avant (--source)")
    noeud = gltf["nodes"][hd.body_index(gltf)]
    prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
    corps = lire_corps(gltf, blob, noeud)
    masque = Image.open(args.masque).convert("RGB")
    m = masque.size[0]
    piece, centre, sommets, dessous = coque(corps, r)
    # Grosses boucles : retirées sous la coque, rentrées dans le crâne à son bord.
    corps["tri"] = corps["tri"][~(sommets[corps["tri"]] > r["retire"]).all(1)]
    vers = corps["pos"] - centre
    corps["pos"] = corps["pos"] - unit(vers) * (doux(sommets, 0.0, 0.5) * r["rentre_m"])[:, None]
    # Peinture : cheveux restants sombres et neutres, hors du masque de peau.
    index = gltf["textures"][gltf["materials"][prim["material"]]["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"]
    vue = gltf["bufferViews"][gltf["images"][index]["bufferView"]]
    a = vue.get("byteOffset", 0)
    image = np.asarray(Image.open(io.BytesIO(blob[a:a + vue["byteLength"]])).convert("RGB"), float) / 255
    h, w = image.shape[:2]
    ids, bary, _ = rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
    champ = interpolate(sommets[:, None].astype(np.float32), corps["tri"], ids, bary)[..., 0]
    champ = np.where(ids >= 0, champ, -2)
    clair = image @ LUMA
    # Duvet peint au bord ; près des oreilles, il descend plus bas sur les anciennes boucles qui restent.
    rayon = interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary) - centre
    direction, rayon = unit(rayon), np.linalg.norm(rayon, axis=-1)
    sous = marge(direction.reshape(-1, 3), r["lisiere"]).reshape(h, w)
    cote = np.abs(angles(direction)[0])
    xs, ys = np.array(r["duvet"], float).T
    bas = np.interp(cote, xs, ys)
    grain = flou(np.random.default_rng(2).normal(0, 1, (h, w)), 1) * 2.5
    part = np.where(champ > -1.01, doux(sous + grain * float(r.get("grain", 1)) * (sous < 1), bas, bas + float(r.get("fondu_duvet_deg", 3.5))), 0) * (ids >= 0)
    part *= rayon < r["portee_m"]
    # Anciennes boucles ternes autour de l'oreille : peintes aussi, la peau (plus rouge) reste.
    elev = angles(direction)[1]
    xs, ys = np.array(r["oreille"], float).T
    monte = elev - np.interp(cote, xs, ys, 90, 90)
    zone = doux(monte, 0, 3) * (ids >= 0) * (champ > -1.01)
    rouge = flou(image[..., 0] - image[..., 2], 2)
    terne = np.maximum(1 - doux(rouge, 0.18, 0.26), 1 - doux(flou(clair, 2), 0.24, 0.3))
    terne = np.maximum(terne, doux(monte, 13, 15))
    pavillon = (np.abs(cote - 100) < 12) & (elev < np.interp(cote, [96, 103], r["pavillon_deg"])) & (rayon > r["pavillon_m"])  # l'oreille, dos compris
    part = np.maximum(part, zone * terne * ~pavillon)
    part = flou(part, 1)[..., None]
    fonce = texture.hex_rgb(r.get("peinture", r["couleur"])) * np.clip(0.8 + 0.4 * (clair / np.maximum(flou(clair, 8), 0.05) - 1), 0.6, float(r.get("clair_max", 1.2)))[..., None]
    image = image * (1 - part) + fonce * part
    corps["tri"] = np.concatenate([corps["tri"], dessous["tri"] + len(corps["pos"])])
    corps.update({c: np.concatenate([corps[c], dessous[c]]) for c in CLES[:4]})
    out = bytearray(blob)
    buf = io.BytesIO()
    Image.fromarray((np.clip(image, 0, 1) * 255).astype(np.uint8)).save(buf, "JPEG", quality=88)
    gltf["images"][index] = {"bufferView": hd._view(gltf, out, buf.getvalue()), "mimeType": "image/jpeg",
                             "name": Path(gltf["images"][index].get("name", "0")).stem}
    matiere = hd._material(gltf, out, texture.ras(r["couleur"], r["reflet"]), hd.IMAGES[0], prim["material"])
    gltf["meshes"][noeud["mesh"]]["primitives"] = [hd._primitive(gltf, out, souder(corps), prim["material"])]
    gltf["meshes"].append({"name": hd.MESH, "primitives": [hd._primitive(gltf, out, souder(piece), matiere)]})
    gltf["nodes"].append({"name": hd.NODE, "mesh": len(gltf["meshes"]) - 1, "skin": noeud["skin"],
                          "extras": {"coiffure_hd": "boucles"}})
    parent = next((n for n in gltf["nodes"] if hd.body_index(gltf) in n.get("children", [])), None)
    (parent["children"] if parent else gltf["scenes"][0]["nodes"]).append(len(gltf["nodes"]) - 1)
    # Les cheveux prennent la place du corps, qui passe après : Godot range les maillages dans l'ordre des
    # nœuds, et le dernier du modèle reste le corps entier, celui qu'on mesure.
    i = gltf["nodes"].index(noeud)
    gltf["nodes"][i], gltf["nodes"][-1] = gltf["nodes"][-1], noeud
    gltf, propre = hd.compact(gltf, bytes(out))
    dossier = ROOT / "assets/personnages" / args.id
    write_glb(str(dossier / f"{args.id}.glb"), gltf, propre)
    p = np.asarray(masque, float) / 255
    petit = np.asarray(Image.fromarray((part[..., 0] * 255).astype(np.uint8)).resize((m, m), Image.BOX), float) / 255
    vert = np.zeros_like(petit)  # peinture sombre : ni peau ni velours, qui la rendrait grise
    neuf = np.stack([p[..., 0] * (1 - petit), vert, np.zeros_like(petit)], -1)
    Image.fromarray((neuf * 255).astype(np.uint8)).save(dossier / f"{args.id}_peau.png", optimize=True)
    print(json.dumps({"id": args.id, "corps": len(corps["tri"]), "coiffure": len(piece["tri"])}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
