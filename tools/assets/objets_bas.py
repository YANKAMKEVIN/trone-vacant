#!/usr/bin/env python3
"""Versions du niveau bas des objets du décor : `<objet>_bas.glb` posé à côté de `<objet>.glb`, moins de triangles et la
même peinture. Liste, parts et taille d'image : `tools/assets/objets_bas.json`.

    GLTF_TRANSFORM_MODULES=…/node_modules python3 tools/assets/objets_bas.py [objet…]   (sans nom : tous)

La peinture des modèles Meshy est découpée en milliers d'îlots : réduire leurs triangles la déchire. Donc :
1. simplifie_permissif.mjs (meshoptimizer) réduit la forme seule ; 2. xatlas la déplie à neuf ; 3. la couleur et la
rugosité de l'original sont reportées sur ce dépliage, au point de surface le plus proche. Relief peint non repris
(économie de carte graphique). Le modèle d'origine n'est jamais touché. Dépendances : numpy, scipy, pillow, xatlas (MIT)."""
from __future__ import annotations

import io
import json
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

ICI = Path(__file__).resolve().parent
RACINE = ICI.parents[1]
sys.path.insert(0, str(ICI))
import quantifier_glb  # noqa: E402
import textures_externes  # noqa: E402

LISTE = ICI / "objets_bas.json"
POINTS = 900_000  # points de peinture relevés sur l'original
PLI = 50.0  # degrés au-delà desquels une arête reste vive
MARGE = 6  # pixels de débord autour de chaque îlot


def sortie_de(source: Path) -> Path:
    return source.with_name(source.stem + "_bas" + source.suffix)


def lire(chemin: Path) -> tuple[np.ndarray, np.ndarray, np.ndarray, dict]:
    """(sommets, uv, faces, document) du seul maillage de [chemin]."""
    doc, corps = textures_externes.lire(chemin)
    (maillage,), noeuds = doc["meshes"], doc["nodes"]
    (part,) = maillage["primitives"]
    if any(k in n for n in noeuds for k in ("matrix", "rotation", "scale", "translation")):
        raise SystemExit(f"{chemin.name} : nœud déplacé, non géré")

    def tableau(i: int) -> np.ndarray:
        a = doc["accessors"][i]
        out = quantifier_glb.read(corps, doc["bufferViews"], a)
        return out / np.iinfo(out.dtype).max if a.get("normalized") else out
    return (tableau(part["attributes"]["POSITION"]).astype(float), tableau(part["attributes"]["TEXCOORD_0"]).astype(float),
            tableau(part["indices"]).reshape(-1, 3).astype(np.int64), doc)


def souder(sommets: np.ndarray, faces: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Un sommet par point de l'espace ; les faces écrasées disparaissent."""
    pas = np.ptp(sommets, axis=0).max() * 1e-4
    _, premier, rang = np.unique(np.round(sommets / pas).astype(np.int64), axis=0, return_index=True, return_inverse=True)
    f = rang.reshape(-1)[faces]
    return sommets[premier], f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 2] != f[:, 0])]


def normales_des_coins(sommets: np.ndarray, faces: np.ndarray, pli: float = PLI) -> np.ndarray:
    """Normale de chaque coin de face (n, 3, 3) : lissée avec ses voisines, sauf au-delà du pli."""
    a, b, c = (sommets[faces[:, i]] for i in range(3))
    grande = np.cross(b - a, c - a)
    unite = grande / np.maximum(np.linalg.norm(grande, axis=1, keepdims=True), 1e-12)
    autour: list[list[int]] = [[] for _ in sommets]
    for i, face in enumerate(faces):
        for s in face:
            autour[s].append(i)
    out, seuil = np.empty((len(faces), 3, 3)), np.cos(np.radians(pli))
    for i, face in enumerate(faces):
        for k, s in enumerate(face):
            proches = np.array(autour[s])
            n = grande[proches[unite[proches] @ unite[i] > seuil]].sum(axis=0) if len(proches) else grande[i]
            taille = np.linalg.norm(n)
            out[i, k] = n / taille if taille > 1e-12 else unite[i]
    return out


def points_peints(sommets, uv, faces, images, nombre=POINTS):
    """Points tirés sur la surface de l'original : (positions, normales, [couleurs de chaque image])."""
    a, b, c = (sommets[faces[:, i]] for i in range(3))
    n = np.cross(b - a, c - a)
    aire = np.linalg.norm(n, axis=1)
    hasard = np.random.default_rng(7)
    tri = hasard.choice(len(faces), nombre, p=aire / aire.sum())
    u, v = hasard.random(nombre), hasard.random(nombre)
    plie = u + v > 1
    u[plie], v[plie] = 1 - u[plie], 1 - v[plie]
    w = np.stack([1 - u - v, u, v], axis=1)[:, :, None]
    ou = (uv[faces[tri]] * w).sum(axis=1)
    couleurs = []
    for image in images:
        h, l = image.shape[:2]
        couleurs.append(image[np.clip((ou[:, 1] % 1 * h).astype(int), 0, h - 1), np.clip((ou[:, 0] % 1 * l).astype(int), 0, l - 1)])
    return (sommets[faces[tri]] * w).sum(axis=1), (n / np.maximum(aire[:, None], 1e-12))[tri], couleurs


def surface_de_l_image(sommets, normales, uv, faces, cote):
    """Pour chaque pixel couvert par une face : (lignes, colonnes, positions, normales)."""
    lignes, colonnes, places, sens = [], [], [], []
    for face in faces:
        p = uv[face] * cote - 0.5
        bas, haut = np.floor(p.min(axis=0)).astype(int), np.ceil(p.max(axis=0)).astype(int)
        x, y = np.meshgrid(np.arange(max(bas[0], 0), min(haut[0], cote - 1) + 1), np.arange(max(bas[1], 0), min(haut[1], cote - 1) + 1))
        e1, e2 = p[1] - p[0], p[2] - p[0]
        d = e1[0] * e2[1] - e1[1] * e2[0]
        if abs(d) < 1e-9 or x.size == 0:
            continue
        dx, dy = x.ravel() - p[0, 0], y.ravel() - p[0, 1]
        s, t = (dx * e2[1] - dy * e2[0]) / d, (dy * e1[0] - dx * e1[1]) / d
        dedans = (s >= -0.05) & (t >= -0.05) & (s + t <= 1.05)
        poids = np.stack([1 - s - t, s, t], axis=1)[dedans]
        lignes.append(y.ravel()[dedans]), colonnes.append(x.ravel()[dedans])
        places.append(poids @ sommets[face]), sens.append(poids @ normales[face])
    return tuple(np.concatenate(v) for v in (lignes, colonnes, places, sens))


def deborder(image: np.ndarray, couvert: np.ndarray, marge: int = MARGE) -> np.ndarray:
    """Étend chaque îlot dans le vide : ni liseré ni couture quand l'image est réduite."""
    from scipy.ndimage import distance_transform_edt
    _, (l, c) = distance_transform_edt(~couvert, return_indices=True)
    return image[l, c]


def ecrire(cible: Path, sommets, normales, uv, faces, matiere: dict, images: dict[str, bytes]) -> None:
    corps, vues, acces = bytearray(), [], []

    def ajoute(donnees: np.ndarray, genre: str, code: int, cible_gl: int, **plus) -> int:
        vues.append({"buffer": 0, "byteOffset": len(corps), "byteLength": donnees.nbytes, "target": cible_gl})
        corps.extend(donnees.tobytes() + b"\0" * (-donnees.nbytes % 4))
        acces.append({"bufferView": len(vues) - 1, "componentType": code, "count": len(donnees), "type": genre, **plus})
        return len(acces) - 1
    s = sommets.astype(np.float32)
    part = {"attributes": {"POSITION": ajoute(s, "VEC3", 5126, 34962, min=s.min(axis=0).tolist(), max=s.max(axis=0).tolist()),
                           "NORMAL": ajoute(normales.astype(np.float32), "VEC3", 5126, 34962),
                           "TEXCOORD_0": ajoute(uv.astype(np.float32), "VEC2", 5126, 34962)},
            "indices": ajoute(faces.reshape(-1).astype(np.uint32), "SCALAR", 5125, 34963), "mode": 4, "material": 0}
    doc = {"asset": {"version": "2.0", "generator": "tools/assets/objets_bas.py"}, "scene": 0, "scenes": [{"nodes": [0]}],
           "nodes": [{"name": "Mesh_0", "mesh": 0}], "meshes": [{"name": "Mesh_0", "primitives": [part]}],
           "materials": [matiere], "textures": [{"source": i} for i in range(len(images))],
           "images": [{"name": Path(n).stem, "uri": n} for n in images],
           "bufferViews": vues, "accessors": acces, "buffers": [{"byteLength": len(corps)}]}
    entete = json.dumps(doc, separators=(",", ":")).encode()
    entete += b" " * (-len(entete) % 4)
    cible.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(entete) + len(corps)) + struct.pack("<I4s", len(entete), b"JSON")
                      + entete + struct.pack("<I4s", len(corps), b"BIN\0") + corps)
    quantifier_glb.slim(str(cible))
    for nom, octets in images.items():
        cible.with_name(nom).write_bytes(octets)


def fabriquer(source: Path, part: float, cote: int, erreur: float) -> Path:
    import xatlas
    from scipy.spatial import cKDTree
    sommets, uv, faces, doc = lire(source)
    matiere = doc["materials"][0]["pbrMetallicRoughness"]
    fichiers = [doc["images"][doc["textures"][matiere[k]["index"]]["source"]]["uri"]
                for k in ("baseColorTexture", "metallicRoughnessTexture")]
    images = [np.asarray(Image.open(source.with_name(f)).convert("RGB")).astype(float) for f in fichiers]
    with tempfile.TemporaryDirectory() as dossier:
        brouillon = Path(dossier) / source.name
        subprocess.run(["node", str(ICI / "simplifie_permissif.mjs"), str(source), str(brouillon), str(part), str(erreur)], check=True)
        forme, _, reste, _ = lire(brouillon)
    forme, reste = souder(forme, reste)
    coins = normales_des_coins(forme, reste).reshape(-1, 3)
    # Un sommet par coin de normale différente, puis le dépliage coupe où il faut.
    cle = np.concatenate([reste.reshape(-1, 1), np.round(coins * 50)], axis=1)
    _, premier, rang = np.unique(cle, axis=0, return_index=True, return_inverse=True)
    v, n, f = forme[reste.reshape(-1)[premier]], coins[premier], rang.reshape(-1, 3)
    atlas = xatlas.Atlas()
    atlas.add_mesh(v.astype(np.float32), f.astype(np.uint32), n.astype(np.float32))
    options = xatlas.PackOptions()
    options.resolution, options.padding, options.bilinear = cote, 3, True
    atlas.generate(pack_options=options)
    origine, f, uv2 = atlas[0]
    v, n, f = v[origine], n[origine], f.astype(np.int64)
    places, sens, couleurs = points_peints(sommets, uv, faces, images)
    lignes, colonnes, p, q = surface_de_l_image(v, n, uv2, f, cote)
    # La normale compte aussi : le dessus d'une planche ne prend pas la peinture du dessous.
    force = np.ptp(sommets, axis=0).max() * 0.06
    _, voisins = cKDTree(np.hstack([places, sens * force])).query(np.hstack([p, q * force]), k=3, workers=-1)
    couvert = np.zeros((cote, cote), bool)
    couvert[lignes, colonnes] = True
    cible, sorties = sortie_de(source), {}
    for nom, couleur, taille in (("couleur", couleurs[0], cote), ("matiere", couleurs[1], cote // 2)):
        image = np.zeros((cote, cote, 3))
        image[lignes, colonnes] = couleur[voisins].mean(axis=1)
        flux = io.BytesIO()
        Image.fromarray(deborder(image, couvert).round().astype(np.uint8)).resize((taille, taille), 1).save(flux, "JPEG", quality=88)
        sorties[f"{cible.stem}_{nom}.jpg"] = flux.getvalue()
    ecrire(cible, v, n, uv2, f, {"name": "Material_0", "doubleSided": True, "pbrMetallicRoughness": {
        "baseColorTexture": {"index": 0}, "metallicRoughnessTexture": {"index": 1}}}, sorties)
    print(f"{cible.relative_to(RACINE)} : {len(faces)} -> {len(f)} triangles, "
          f"{(cible.stat().st_size + sum(map(len, sorties.values()))) // 1024} Ko, îlots {atlas.chart_count}")
    return cible


def main(noms: list[str]) -> int:
    liste = json.loads(LISTE.read_text(encoding="utf-8"))
    for chemin, (part, cote) in liste["objets"].items():
        source = RACINE / chemin
        if not noms or source.stem in noms:
            fabriquer(source, part, cote, liste["erreur"])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
