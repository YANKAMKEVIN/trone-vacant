#!/usr/bin/env python3
"""Corps de Mère Étondè (chapitres 9 et 14) et de Mère Aya, tirés de celui de Sœur Ahou sans génération.

Étondè partageait le corps armé de Ramata avec Yandé : épaulière, faucille, bras dorés. Elle a
maintenant son fichier : la robe et le visage mûr d'Ahou, repeints d'après sa figure 2D (pagne et
coiffe bleus à vagues blanches, colliers et bracelets de corail et de cauris), sans or.
1. tenue : chaque texel du corps connaît sa place en 3D ; l'étoffe devient bleue, les vagues suivent
   l'ourlet, les bandages des poignets deviennent des bracelets, la peau est unie ;
2. visage : fissures dorées de la repeinture recouvertes, cou et tempes ramenés à la peau, foulard bleu ;
3. colliers : perles modelées, ajoutées au maillage du corps (même matériau, même squelette).

Usage : python3 tools/assets/corps_etonde.py [etonde|mere_aya]
Réglages : data/personnages/corps_<id>.json ; `base` y reprend ceux d'un autre, puis chaque clé écrite remplace."""
from __future__ import annotations

import io
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
from coiffure_a_part import write_glb  # noqa: E402
from couronne import doux, geodesique, lisser  # noqa: E402
from crane import inpaint  # noqa: E402
from glb_alleger import accessor_array, read_glb  # noqa: E402
from raster import dilate, interpolate, rasterize  # noqa: E402
from retouche_visage import LUMA, champ, ellipse, flou, recouvrir  # noqa: E402
from tete import nearest  # noqa: E402
from texture import hex_rgb  # noqa: E402



def reglages(nom: str) -> dict:
    """Réglages de [nom], posés par-dessus ceux de sa `base` s'il en a une."""
    def poser(dessous: dict, dessus: dict) -> dict:
        return dessous | {k: poser(dessous[k], v) if isinstance(v, dict) and isinstance(dessous.get(k), dict) else v
                          for k, v in dessus.items()}
    r = json.loads((ROOT / f"data/personnages/corps_{nom}.json").read_text(encoding="utf-8"))
    return poser(reglages(r["base"]), r) if "base" in r else r


def image_de(gltf: dict, blob: bytes, prim: dict) -> tuple[int, np.ndarray]:
    mat = gltf["materials"][prim["material"]]["pbrMetallicRoughness"]["baseColorTexture"]["index"]
    index = gltf["textures"][mat]["source"]
    vue = gltf["bufferViews"][gltf["images"][index]["bufferView"]]
    a = vue.get("byteOffset", 0)
    return index, np.asarray(Image.open(io.BytesIO(blob[a:a + vue["byteLength"]])).convert("RGB"), float) / 255


def ombre(lum: np.ndarray, rayon: int, force: float) -> np.ndarray:
    """Plis seuls : clarté rapportée à la clarté d'ensemble autour, bornée."""
    return np.clip(np.maximum(lum, 0.03) / np.maximum(flou(lum, rayon), 0.05), 0.5, 1.35) ** force


def vagues(haut: np.ndarray, tour: np.ndarray, r: dict) -> np.ndarray:
    """Part de blanc (0 à 1) : des lignes ondulées à [lignes] hauteurs (m), [tour] en radians."""
    out = np.zeros_like(haut)
    for y, creux, nombre, demi in r["lignes"]:
        onde = y + creux * np.abs(np.sin(tour * nombre / 2)) ** 1.5
        out = np.maximum(out, 1 - doux(np.abs(haut - onde), demi * 0.6, demi))
    return out


def lisser_bord(peau: np.ndarray, corps: dict, atlas: tuple, passes: int) -> np.ndarray:
    """Limite peau / étoffe (0 à 1) relue sur les sommets soudés et lissée de voisin en voisin : le bord
    suit le maillage, sans les dents de la classification au texel. [atlas] : (ids, barycentriques)."""
    ids, bary = atlas
    _, soude = np.unique(np.round(corps["pos"], 4), axis=0, return_inverse=True)
    tri = soude.reshape(-1)[corps["tri"]]
    dans = ids >= 0
    n = tri.max() + 1
    somme, nombre = np.zeros(n), np.zeros(n)
    for k in range(3):
        poids = bary[..., k][dans] ** 2
        somme += np.bincount(tri[ids[dans], k], weights=poids * peau[dans], minlength=n)
        nombre += np.bincount(tri[ids[dans], k], weights=poids, minlength=n)
    champ_ = lisser(somme / np.maximum(nombre, 1e-9) + 1.0, tri, np.full(n, 0.5), passes) - 1.0
    out = np.zeros(ids.shape)
    out[dans] = (champ_[tri[ids[dans]]] * bary[dans]).sum(-1)
    return out


def bord_robe(pos: np.ndarray, r: dict) -> np.ndarray:
    """Distance (m) au bord de la robe, positive sur la peau : encolure en U et emmanchures."""
    x = np.abs(pos[..., 0])
    bas = np.where(pos[..., 2] > r["z"], r["devant"], r["dos"])
    col = np.where(x < r["large"], pos[..., 1] - bas - (x / r["large"]) ** r["creux"] * (r["haut"] - bas), -1)
    ys, xs = np.array(r["emmanchure"], float).T
    return np.maximum(col, x - np.interp(pos[..., 1], ys, xs))


def tenue(image: np.ndarray, pos: np.ndarray, plein: np.ndarray, r: dict, bords) -> tuple[np.ndarray, np.ndarray]:
    """(texture du corps, masque de peau) ; [pos] : place 3D de chaque texel ; [bords] : lisse la limite."""
    lum = image @ LUMA
    chroma = image.max(-1) - image.min(-1)
    x, y, z = np.abs(pos[..., 0]), pos[..., 1], pos[..., 2]
    bras, pied = (x > r["bras_x"]) & (y > 1.0), y < r["ourlet"]
    cou = (y > r["cou_y"]) & (x < r["bras_x"])
    brun = (image[..., 0] > image[..., 2] * 1.18) & (chroma > 0.06)
    clair_ou_bleu = ((lum > 0.42) & (chroma < 0.16)) | (image[..., 2] > image[..., 0] * 1.05) & (lum > 0.08)
    bracelet = (y > 1.0) & (x > r["bracelet_x"][0]) & (x < r["bracelet_x"][1])
    loin = (bras & (x > r["epaule_x"])) | ((y > r["col_y"]) & (x < 0.09))
    loin |= (y > r["gorge_y"]) & (x < 0.05) & (z > 0)
    peau = loin | (bras & ~clair_ou_bleu) | (cou & brun)
    # Taches isolées absorbées ; hors du cou et des bras, tout est étoffe.
    peau = ((flou(peau.astype(float), 3) > 0.5) & (bras | cou)) | pied | loin
    limite = bords(peau.astype(float))
    ourle = plein & (bras | cou) & (limite > r["ourle"][0]) & (limite < 0.5) & ~bracelet
    peau = np.where(bras | cou, limite >= 0.5, peau) & ~bracelet
    if "encolure" in r:  # bords de la robe tracés en 3D : une courbe nette, un ourlet fin et régulier
        ecart = bord_robe(pos, r["encolure"])
        haut_ = y > r["encolure"]["bas_y"]
        peau = np.where(haut_, ecart > 0, peau & pied) & ~bracelet
        ourle = plein & haut_ & (ecart <= 0) & (ecart > -r["encolure"]["ourlet_m"])
    ceinture = ~bras & ~pied & (y > r["ceinture_y"][0]) & (y < r["ceinture_y"][1])
    plis = ombre(lum, 14, 0.8)[..., None]
    if "encolure" in r:  # les ombres peintes des coutures d'Ahou dessinaient des bandes sombres
        plis = np.where(haut_[..., None], np.clip(plis, 0.96, 1.06), plis)
    if "plis_bornes" in r:  # étoffe claire : la crasse des coutures d'Ahou y ferait des traits noirs
        plis = np.clip(plis, *r["plis_bornes"])
    blanc = vagues(y, np.arctan2(pos[..., 0], z), r)
    blanc = np.where(ceinture, 0, blanc)[..., None]
    out = (hex_rgb(r["etoffe"]) * (1 - blanc) + hex_rgb(r["motif"]) * blanc) * plis
    out = np.where(ceinture[..., None], hex_rgb(r["ceinture"]) * plis, out)
    out = np.where(ourle[..., None], hex_rgb(r.get("ourlet_teinte", r["ceinture"])), out)
    rang = np.floor(x / 0.009).astype(int) % 4 == 0
    perles = np.where(rang[..., None], hex_rgb(r["cauri"]), hex_rgb(r["corail"]))
    perles = perles * (0.72 + 0.28 * np.abs(np.sin(x / 0.009 * np.pi)))[..., None]
    out = np.where(bracelet[..., None], perles, out)
    ton = np.clip(np.maximum(lum, 0.02) / 0.2, 0.86, 1.16)
    unie = hex_rgb(r["peau"]) * flou(np.where(peau, ton, 1.0), 2)[..., None]
    out = np.where(peau[..., None], unie, out)
    masque = (peau & plein).astype(float)
    return dilate(np.where(plein[..., None], out, 0), plein, 10), dilate(masque[..., None], plein, 10)[..., 0]


def tete(image: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """(texture du visage, masque de peau) : retouches, peau étendue au cou, foulard bleu à vagues."""
    for copie in r["copies"]:
        image = recouvrir(image, copie, float(r["axe"]))
    forme = image.shape[:2]
    v, u = np.meshgrid(np.arange(forme[0]) / forme[0], np.arange(forme[1]) / forme[1], indexing="ij")
    visage = champ(forme, [r["visage"]], 3)
    visage = np.maximum(visage, doux(v, r["cou_v"], r["cou_v"] + 0.008))
    for x, y, rx, ry in r["lisses"]:
        doux_ = flou(ellipse(forme, x, y, rx, ry).astype(float), 2)[..., None]
        image = image * (1 - doux_) + flou(inpaint(image, ellipse(forme, x, y, rx + 3, ry + 3)), 2) * doux_
    lum = image @ LUMA
    # Hors du visage, peau unie ; dedans, la clarté d'ensemble est ramenée à celle du milieu.
    sain = champ(forme, [r["sain"]], 1) > 0.5
    ton = np.median(image[tuple(slice(*b) for b in r["reference"])].reshape(-1, 3), 0)
    fondu = np.where(sain, np.clip(flou(sain.astype(float), 34) * 2 - 1, 0, 1), 0)[..., None]
    plein = image * fondu + ton * (1 - fondu)
    clarte = np.maximum(flou(plein @ LUMA, 40), 0.02)
    chair = plein * (np.clip((ton @ LUMA) / clarte, 0.75, 1.8) ** float(r["unir"]))[..., None]
    # Même peau que le cou et les bras.
    chair = chair * hex_rgb(r["peau"]) / ton
    # Cheveux gris de la lisière : gris chaud, sans grain ni reflet vert.
    gris = champ(forme, r["cheveux"], 5)[..., None]
    grain = np.random.default_rng(3).normal(0, 1, forme)
    grain = 1 + 0.5 * flou(grain, 1)
    chair = chair * (1 - gris) + hex_rgb(r["gris"]) * grain[..., None] * gris
    ligne = np.zeros(forme)
    for centre, creux, nombre, demi in r["bandes"]:
        ecart = np.abs(v - centre - creux * np.sin(u * 2 * np.pi * nombre))
        ligne = np.maximum(ligne, 1 - doux(ecart, demi * 0.6, demi))
    foulard = hex_rgb(r["etoffe"]) * (1 - ligne[..., None]) + hex_rgb(r["motif"]) * ligne[..., None]
    foulard = foulard * np.clip(ombre(flou(lum, 5), 30, 0.9), *r.get("plis_bornes", (0, 9)))[..., None]
    # Coins des yeux, hors du masque de peau : ternis, sinon le matériau y lit de l'or.
    autour = np.zeros(forme)
    for x, y, rx, ry in r["yeux"]:
        autour = np.maximum(autour, flou(ellipse(forme, x, y, rx * 1.6, ry * 1.9).astype(float), 4))
    haut = chair.max(-1, keepdims=True)
    sature = 1 - chair.min(-1, keepdims=True) / np.maximum(haut, 1e-3)
    part = np.minimum(1, 0.42 / np.maximum(sature, 1e-3)) * autour[..., None] + 1 - autour[..., None]
    chair = haut - (haut - chair) * part
    out = chair * visage[..., None] + foulard * (1 - visage[..., None])
    masque = visage * (1 - gris[..., 0])
    for x, y, rx, ry in r["yeux"]:
        masque = np.minimum(masque, 1 - flou(ellipse(forme, x, y, rx, ry).astype(float), 3))
    return out, masque


def pose(origine: np.ndarray, d: np.ndarray, pos: np.ndarray, tri: np.ndarray) -> np.ndarray:
    """Premier point du maillage touché depuis [origine] dans la direction [d]."""
    a, e1, e2 = pos[tri[:, 0]], pos[tri[:, 1]] - pos[tri[:, 0]], pos[tri[:, 2]] - pos[tri[:, 0]]
    h = np.cross(d, e2)
    det = (e1 * h).sum(1)
    inv = 1 / np.where(np.abs(det) < 1e-12, 1e-12, det)
    s = origine - a
    u = (s * h).sum(1) * inv
    q = np.cross(s, e1)
    v, t = (q @ d) * inv, (e2 * q).sum(1) * inv
    ok = (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 0)
    return origine + d * t[ok].min() if ok.any() else np.full(3, np.nan)


def fil(rang: dict, pos: np.ndarray, tri: np.ndarray) -> np.ndarray:
    """Tour fermé du collier posé sur le corps : devant en U, par-dessus les épaules, puis la nuque."""
    large, haut, tombe = rang["large_m"], rang["y"], rang["tombe_m"]
    t = np.linspace(-1, 1, 61)
    devant = [pose(np.array([large * k, haut - tombe * (1 - abs(k) ** 2.4), 0.4]), np.array([0, 0, -1.0]), pos, tri)
              for k in t]
    z = np.linspace(devant[-1][2] - 0.01, rang["nuque_z"], 25)
    gauche = [pose(np.array([large, 1.6, k]), np.array([0, -1.0, 0]), pos, tri) for k in z]
    droite = [pose(np.array([-large, 1.6, k]), np.array([0, -1.0, 0]), pos, tri) for k in z[::-1]]
    y = np.linspace(gauche[-1][1], droite[0][1], 41)
    nuque = [pose(np.array([large * (1 - 2 * i / 40), b, -0.4]), np.array([0, 0, 1.0]), pos, tri)
             for i, b in enumerate(y)]
    ligne = np.array(devant + gauche + nuque + droite)
    ligne = ligne[~np.isnan(ligne[:, 0])]
    # Coins et sauts adoucis : moyenne glissante sur le tour fermé.
    tour = np.concatenate([ligne[-4:], ligne, ligne[:4]])
    return np.stack([np.convolve(tour[:, k], np.ones(9) / 9, "valid") for k in range(3)], 1)


def colliers(corps: dict, r: dict, cases: dict) -> dict:
    """Rangs de perles qui se touchent, un cauri toutes les [cauri_tous] ; perles fines devant."""
    fines, legeres = geodesique(2), geodesique(1)
    parts, n = {"pos": [], "nrm": [], "uv": [], "w": [], "tri": []}, 0
    for rang in r["rangs"]:
        rayon = float(rang["perle_m"])
        ligne = fil(rang, corps["pos"], corps["tri"])
        dehors = ligne - np.array(r["centre"])
        ligne = ligne + dehors / np.linalg.norm(dehors, axis=1, keepdims=True) * rayon * 0.7
        ligne = np.vstack([ligne, ligne[:1]])
        long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(ligne, axis=0), axis=1))])
        tous = int(rang["cauri_tous"])
        combien = int(long[-1] / (rayon * 1.95) / tous) * tous
        milieu = long[int(np.argmin(np.abs(ligne[:61, 0])))]
        ou = (milieu + np.arange(combien) * long[-1] / combien) % long[-1]
        places = np.stack([np.interp(ou, long, ligne[:, k]) for k in range(3)], 1)
        for i, p in enumerate(places):
            d, tri = fines if p[2] > r["devant_z"] else legeres
            cauri = i % tous == 0
            parts["pos"].append(p + d * rayon * (np.array([0.8, 1.35, 0.8]) if cauri else 1.0))
            parts["nrm"].append(d)
            parts["uv"].append(np.repeat([cases["cauri" if cauri else "corail"]], len(d), 0))
            parts["w"].append(np.repeat(corps["w"][nearest(p[None], corps["pos"])], len(d), 0))
            parts["tri"].append(tri + n)
            n += len(d)
    return {k: np.concatenate(v) for k, v in parts.items()}


def pan(tete3d: dict, z_max: float, monte: float) -> dict:
    """Le pan du foulard qui pend derrière a la même longitude que la nuque : sa carte remonte de
    [monte] dans l'étoffe, sinon son bout prend la couleur de la peau. Sommets de bord dédoublés."""
    derriere = tete3d["pos"][tete3d["tri"]][..., 2].mean(1) < z_max
    vus = np.unique(tete3d["tri"][derriere])
    neuf = np.arange(len(tete3d["pos"]))
    neuf[vus] = len(neuf) + np.arange(len(vus))
    out = {k: np.vstack([tete3d[k], tete3d[k][vus]]) for k in ("pos", "nrm", "uv", "w")}
    out["uv"][len(tete3d["uv"]):, 1] -= monte
    out["tri"] = np.where(derriere[:, None], neuf[tete3d["tri"]], tete3d["tri"])
    return out


def miettes(corps: dict, taille: tuple[int, int], r: dict, case: list) -> int:
    """Triangles de la jupe grands de quelques texels : leur couleur bave sur celle des voisins de
    l'atlas (taches brunes). Ils prennent la case unie de l'étoffe. Rend leur nombre."""
    p = corps["uv"][corps["tri"]] * taille
    a, b = p[:, 1] - p[:, 0], p[:, 2] - p[:, 0]
    aire = np.abs(a[:, 0] * b[:, 1] - a[:, 1] * b[:, 0]) / 2
    y = corps["pos"][corps["tri"]][..., 1]
    choix = (aire < r["miettes_px"]) & (y.min(1) > r["ourlet"] + 0.03) & (y.max(1) < r["ceinture_y"][0])
    vus = corps["tri"][choix].reshape(-1)
    n = len(corps["pos"])
    for k in ("pos", "nrm", "w"):
        corps[k] = np.vstack([corps[k], corps[k][vus]])
    corps["uv"] = np.vstack([corps["uv"], np.repeat([case], len(vus), 0)])
    corps["tri"][choix] = n + np.arange(len(vus)).reshape(-1, 3)
    return int(choix.sum())


def reprise(corps: dict, zone: list, case: list) -> dict:
    """Le devant de la jupe d'Ahou est troué : une pièce d'étoffe unie, tendue juste derrière le tissu
    sur la [zone] (x0, x1, y0, y1), bouche les jours sans rien couvrir."""
    xs, ys = np.linspace(zone[0], zone[1], 9), np.linspace(zone[2], zone[3], 11)
    bord = [(x, y, pose(np.array([x, y, 0.5]), np.array([0, 0, -1.0]), corps["pos"], corps["tri"])[2])
            for y in ys for x in (xs[0], xs[-1])]
    a = np.array(bord)
    plan, *_ = np.linalg.lstsq(np.stack([a[:, 0], a[:, 1], np.ones(len(a))], 1), a[:, 2], rcond=None)
    pos = np.array([[x, y, plan @ [x, y, 1] - 0.002] for y in ys for x in xs])
    tri = [t for j in range(10) for i in range(8) for k in [j * 9 + i]
           for t in ((k, k + 1, k + 10), (k, k + 10, k + 9))]
    return {"pos": pos, "nrm": np.repeat([[0.0, 0.0, 1.0]], len(pos), 0), "uv": np.repeat([case], len(pos), 0),
            "w": corps["w"][nearest(pos, corps["pos"])], "tri": np.array(tri)}


def lire(gltf: dict, blob: bytes, noeud: dict) -> dict:
    prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
    out = hd._mesh(gltf, blob, noeud)
    out["uv"] = accessor_array(gltf, blob, prim["attributes"]["TEXCOORD_0"]).astype(float)
    out["w"] = hd.dense(out["j"], out["w"], len(gltf["skins"][noeud["skin"]]["joints"]))
    return out


def remplacer(gltf: dict, out: bytearray, index: int, image: np.ndarray, nom: str,
              qualite: int = 90, couleur: int = 0) -> None:
    buf = io.BytesIO()
    Image.fromarray((np.clip(image, 0, 1) * 255).astype(np.uint8)).save(buf, "JPEG", quality=qualite,
                                                                       subsampling=couleur)
    gltf["images"][index] = {"bufferView": hd._view(gltf, out, buf.getvalue()), "mimeType": "image/jpeg", "name": nom}


def main() -> int:
    nom_corps = sys.argv[1] if len(sys.argv) > 1 else "etonde"
    r = reglages(nom_corps)
    dossier = ROOT / "assets/personnages" / nom_corps
    gltf, blob = read_glb(str(ROOT / r["source"]))
    noeud = gltf["nodes"][hd.body_index(gltf)]
    prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
    noeud_v = gltf["nodes"][hd.find(gltf, "Visage")]
    visage = gltf["meshes"][noeud_v["mesh"]]["primitives"][0]
    corps, tete3d = lire(gltf, blob, noeud), lire(gltf, blob, noeud_v)
    i_corps, image = image_de(gltf, blob, prim)
    i_tete, peinte = image_de(gltf, blob, visage)
    h, w = image.shape[:2]
    ids, bary, _ = rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
    pos = interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary)
    peinture, masque = tenue(image, pos, ids >= 0, r["tenue"],
                            lambda peau: lisser_bord(peau, corps, (ids, bary), r["tenue"]["ourle"][1]))
    # Deux cases unies de l'atlas, dans un coin vide, portent la couleur des perles.
    cases = {}
    for nom, (cx, cy) in r["colliers"]["cases"].items():
        assert (ids[cy - 6:cy + 6, cx - 6:cx + 6] < 0).all(), f"case {nom} occupée"
        peinture[cy - 6:cy + 6, cx - 6:cx + 6] = hex_rgb(r["tenue"][nom])
        masque[cy - 6:cy + 6, cx - 6:cx + 6] = 0
        cases[nom] = [cx / w, cy / h]
    face, masque_v = tete(peinte, r["visage"])
    petits = miettes(corps, (w, h), r["tenue"], cases["etoffe"])
    perles = colliers(corps, r["colliers"], cases)
    tout = corps
    for piece in (perles, reprise(corps, r["tenue"]["reprise"], cases["etoffe"])):
        n = len(tout["pos"])
        tout = {k: np.vstack([tout[k], piece[k] + (n if k == "tri" else 0)]) for k in ("pos", "nrm", "uv", "w", "tri")}
    out = bytearray(blob)
    gltf["meshes"][noeud["mesh"]]["primitives"] = [hd._primitive(gltf, out, tout, prim["material"])]
    tete3d = pan(tete3d, r["visage"]["pan_z"], r["visage"]["pan_monte"])
    gltf["meshes"][noeud_v["mesh"]]["primitives"] = [hd._primitive(gltf, out, tete3d, visage["material"])]
    remplacer(gltf, out, i_corps, peinture, "0")
    remplacer(gltf, out, i_tete, face, "visage")
    gltf, propre = hd.compact(gltf, bytes(out))
    dossier.mkdir(parents=True, exist_ok=True)
    write_glb(str(dossier / f"{nom_corps}.glb"), gltf, propre)
    for nom, m, taille in ((f"{nom_corps}_peau", masque, (512, 512)), (f"{nom_corps}_visage_peau", masque_v, (1024, 512))):
        petit = np.asarray(Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8)).resize(taille, Image.BOX))
        Image.fromarray(np.stack([petit, petit * 0, petit * 0], -1)).save(dossier / f"{nom}.png", optimize=True)
    print(json.dumps({"corps": len(tout["tri"]), "perles": len(perles["tri"]), "miettes": petits}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
