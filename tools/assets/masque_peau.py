#!/usr/bin/env python3
"""Masque de peau d'un personnage (charte des peaux, docs/tech/peaux.md).

Les modèles Meshy n'ont qu'une texture pour tout le corps : le moteur ne sait pas où est la
peau. Ce script la retrouve sans intervention :
1. il lit le GLB (sommets, UV, os, poids) et sa texture ;
2. il prend la couleur des mains (sommets portés à 70 % au moins par les os de la main et des
   doigts), à défaut celle du visage (os de la tête, face avant), comme référence de la peau ;
3. il garde, dans la texture, les texels proches de cette couleur (écart ΔE en Lab, fondu doux)
   et couverts par le maillage.

Sortie : <dossier>/<id>_peau.png (niveaux de gris, 512 px [D]) et, sur la sortie standard, la
teinte mesurée (sRGB hexadécimal) à recopier dans data/personnages/peau.json (« mesuree »).

Usage : tools/assets/masque_peau.py assets/personnages/<id>/<id>.glb [--taille 512] [--apercu x.png]
"""
from __future__ import annotations

import argparse
import io
import json
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

# Écart de couleur (ΔE 1976) en deçà duquel un texel est de la peau, puis fondu jusqu'au
# second seuil [D]. Choisis sur Kamé, Alma et Essomba (planche docs/tech/peaux.md).
DELTA_PLEIN = 14.0
DELTA_NUL = 26.0
SEUIL_MAIN = 0.7
# Part de la teinte cible dans la peau rendue [D].
CORRECTION = 0.6
POIDS_LAB = np.array([0.6, 1.25, 1.25])
# Écart toléré pour qu'un triangle prolonge la peau de son voisin [D].
DELTA_CROISSANCE = 22.0
# (texel plein, texel nul, croissance) : écarts ΔE pondérés pour les mains et pour le visage [D].
TOLERANCE_MAINS = (DELTA_PLEIN, DELTA_NUL, DELTA_CROISSANCE)
TOLERANCE_VISAGE = (20.0, 34.0, 30.0)
# Os où la peau se montre (bras, mains, jambes) ; le torse porte presque toujours un vêtement.
LIMBES = ("Shoulder", "Arm", "Hand", "Leg", "Foot", "Toe")
# Écart maximal entre deux triangles voisins : un bord de vêtement arrête la croissance [D].
DELTA_PAS = 14.0
COMPONENTS = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
SIZES = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def lire_glb(path: Path) -> tuple[dict, bytes]:
    data = path.read_bytes()
    json_len = struct.unpack_from("<I", data, 12)[0]
    gltf = json.loads(data[20:20 + json_len])
    offset = 20 + json_len
    bin_len = struct.unpack_from("<I", data, offset)[0]
    return gltf, data[offset + 8:offset + 8 + bin_len]


def accessor(gltf: dict, blob: bytes, index: int) -> np.ndarray:
    acc = gltf["accessors"][index]
    view = gltf["bufferViews"][acc["bufferView"]]
    dtype = np.dtype(COMPONENTS[acc["componentType"]])
    width = SIZES[acc["type"]]
    start = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
    stride = view.get("byteStride", 0) or dtype.itemsize * width
    raw = np.frombuffer(blob, dtype=np.uint8, count=stride * (acc["count"] - 1) + dtype.itemsize * width,
                        offset=start)
    rows = np.lib.stride_tricks.as_strided(raw, shape=(acc["count"], dtype.itemsize * width), strides=(stride, 1))
    values = np.ascontiguousarray(rows).view(dtype).reshape(acc["count"], width).astype(np.float64)
    if acc.get("normalized") and dtype != np.float32:
        values /= np.iinfo(dtype).max
    return values


def texture(gltf: dict, blob: bytes) -> Image.Image:
    image = gltf["images"][0]
    view = gltf["bufferViews"][image["bufferView"]]
    start = view.get("byteOffset", 0)
    return Image.open(io.BytesIO(blob[start:start + view["byteLength"]])).convert("RGB")


def srgb_vers_lab(rgb: np.ndarray) -> np.ndarray:
    c = rgb / 255.0
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = lin @ m.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def poids_os(joints: np.ndarray, weights: np.ndarray, wanted: set[int]) -> np.ndarray:
    total = np.zeros(len(joints))
    for k in range(joints.shape[1]):
        total += np.where(np.isin(joints[:, k].astype(int), list(wanted)), weights[:, k], 0.0)
    return total


def triangles_de_peau(indices: np.ndarray, uv: np.ndarray, positions: np.ndarray, seeds: np.ndarray,
                      pixels: np.ndarray, reference: np.ndarray, allowed: np.ndarray,
                      tolerance: float) -> np.ndarray:
    """Triangles de peau : on part des mains (ou du visage) et on s'étend, de voisin en voisin sur
    la surface, tant que la couleur du triangle reste celle de la peau et que le triangle est porté
    par un os où la peau se montre ([allowed] : membres, ou tête et cou). Un vêtement de cuir de la
    même couleur sur le torse, ou séparé de la peau (une robe, une sacoche), n'est jamais atteint."""
    h, w = pixels.shape[:2]
    corners = uv[indices]  # (n, 3, 2)
    points = np.concatenate([corners, corners.mean(axis=1, keepdims=True)], axis=1)
    px = np.clip((points[..., 0] * w).astype(int), 0, w - 1)
    py = np.clip((points[..., 1] * h).astype(int), 0, h - 1)
    colors = srgb_vers_lab(pixels[py, px]).mean(axis=1)
    close = (np.linalg.norm((colors - reference) * POIDS_LAB, axis=1) < tolerance) & allowed
    # Voisins : sommets soudés par leur position (Meshy coupe les UV, pas la surface).
    keys = np.round(positions * 2000).astype(np.int64)
    _, weld = np.unique(keys, axis=0, return_inverse=True)
    weld = weld.reshape(-1)
    by_vertex: dict[int, list[int]] = {}
    for t, tri in enumerate(weld[indices]):
        for v in tri:
            by_vertex.setdefault(int(v), []).append(t)
    chosen = np.zeros(len(indices), dtype=bool)
    start = np.where(seeds[indices].any(axis=1) & close)[0]
    stack = list(start)
    chosen[start] = True
    while stack:
        t = stack.pop()
        for v in weld[indices[t]]:
            for n in by_vertex[int(v)]:
                step = np.linalg.norm((colors[n] - colors[t]) * POIDS_LAB)
                if not chosen[n] and close[n] and step < DELTA_PAS:
                    chosen[n] = True
                    stack.append(n)
    return chosen


def reference_de(pixels: np.ndarray, uv: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Couleur de référence (Lab, sRGB) des texels sous [uv] : le cœur de la distribution, sans
    bracelet, sourcil ni barbe."""
    h, w = pixels.shape[:2]
    px = np.clip((uv[:, 0] * w).astype(int), 0, w - 1)
    py = np.clip((uv[:, 1] * h).astype(int), 0, h - 1)
    rgb = pixels[py, px]
    samples = srgb_vers_lab(rgb)
    median = np.median(samples, axis=0)
    spread = np.linalg.norm((samples - median) * POIDS_LAB, axis=1)
    close = spread <= np.percentile(spread, 60)
    return samples[close].mean(axis=0), rgb[close].mean(axis=0)


def masque(path: Path, size: int) -> tuple[Image.Image, str, int]:
    gltf, blob = lire_glb(path)
    prim = gltf["meshes"][0]["primitives"][0]
    attrs = prim["attributes"]
    uv = accessor(gltf, blob, attrs["TEXCOORD_0"])
    joints = accessor(gltf, blob, attrs["JOINTS_0"])
    weights = accessor(gltf, blob, attrs["WEIGHTS_0"])
    normals = accessor(gltf, blob, attrs["NORMAL"])
    positions = accessor(gltf, blob, attrs["POSITION"])
    indices = accessor(gltf, blob, prim["indices"]).astype(int).reshape(-1, 3)
    names = [gltf["nodes"][i]["name"] for i in gltf["skins"][0]["joints"]]
    hand = {i for i, n in enumerate(names) if "Hand" in n}
    head = {i for i, n in enumerate(names) if n.endswith(("Head", ":Head")) and "HeadTop" not in n}
    tex = texture(gltf, blob)
    pixels = np.asarray(tex, dtype=np.float64)
    h, w = pixels.shape[:2]
    hands = poids_os(joints, weights, hand) >= SEUIL_MAIN
    # Visage : os de la tête, face avant (le modèle regarde vers +z ou −z), sous le haut du crâne.
    top = positions[:, 1].max()
    height = top - positions[:, 1].min()
    face = (poids_os(joints, weights, head) >= 0.9) & (np.abs(normals[:, 2]) > 0.6) & \
        (positions[:, 1] < top - 0.08 * height)
    # Os dominant de chaque sommet : la peau ne s'étend que sur les membres, ou sur la tête et le cou.
    dominant = np.take_along_axis(joints.astype(int), weights.argmax(axis=1)[:, None], 1)[:, 0]
    limb_bones = np.array([any(k in n for k in LIMBES) and "UpLeg" not in n for n in names])
    head_bones = np.array([n.endswith(("Head", "Neck")) for n in names])
    limbs = limb_bones[dominant][indices].all(axis=1)
    heads = head_bones[dominant][indices].all(axis=1)
    small = tex.resize((size, size), Image.LANCZOS)
    lab = srgb_vers_lab(np.asarray(small, dtype=np.float64))
    cover = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(cover)
    soft = np.zeros(lab.shape[:2])
    references = []
    # Mains et visage ont chacun leur référence (la texture ne les peint pas toujours pareil) ;
    # le visage tolère plus d'écart (ombres peintes, lèvres, paupières).
    for seeds, allowed, (plein, nul, croissance) in ((hands, limbs, TOLERANCE_MAINS),
                                                    (face, heads, TOLERANCE_VISAGE)):
        if seeds.sum() < 30:
            continue
        reference, rgb = reference_de(pixels, uv[seeds])
        references.append((int(seeds.sum()), rgb))
        # La clarté varie avec l'ombre peinte dans la texture : elle compte moins que la teinte.
        delta = np.linalg.norm((lab - reference) * POIDS_LAB, axis=-1)
        region = Image.new("L", (size, size), 0)
        region_draw = ImageDraw.Draw(region)
        chosen = triangles_de_peau(indices, uv, positions, seeds, pixels, reference, allowed, croissance)
        for tri in indices[chosen]:
            region_draw.polygon([(uv[i, 0] * size, uv[i, 1] * size) for i in tri], fill=255)
        inside = np.asarray(region, dtype=np.float64) / 255.0
        soft = np.maximum(soft, inside * np.clip((nul - delta) / (nul - plein), 0.0, 1.0))
        draw.bitmap((0, 0), region, fill=255)
    result = soft
    # Teinte mesurée : celle des mains (le visage porte barbe, sourcils et cheveux), sinon le visage.
    mean_rgb = references[0][1]
    hexa = "%02x%02x%02x" % tuple(int(round(v)) for v in mean_rgb)
    count = sum(r[0] for r in references)
    return Image.fromarray((result * 255).astype(np.uint8), "L"), hexa, count


def teinte_proche(hexa: str, palette: dict) -> str:
    """Teinte de la palette d'Ekondo la plus proche de la teinte mesurée (écart en Lab)."""
    def lab(h: str) -> np.ndarray:
        return srgb_vers_lab(np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)]], dtype=np.float64))[0]
    return min(palette, key=lambda name: float(np.linalg.norm(lab(palette[name]) - lab(hexa))))


def ecrire(glb: Path, mask: Path, hexa: str) -> None:
    root = Path(__file__).resolve().parents[2]
    path = root / "data/personnages/peau.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    ident = glb.stem
    entry = data["personnages"].get(ident, {})
    entry["masque"] = "res://" + str(mask.resolve().relative_to(root))
    entry["mesuree"] = hexa
    entry.setdefault("cible", teinte_proche(hexa, data["teintes"]))
    entry.setdefault("correction", CORRECTION)
    data["personnages"][ident] = entry
    data["personnages"] = dict(sorted(data["personnages"].items()))
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("glb", type=Path)
    parser.add_argument("--taille", type=int, default=512)
    parser.add_argument("--ecrire", action="store_true",
                        help="inscrit le personnage dans data/personnages/peau.json")
    parser.add_argument("--apercu", type=Path, help="texture assombrie hors de la peau, pour relire")
    args = parser.parse_args()
    image, hexa, count = masque(args.glb, args.taille)
    out = args.glb.with_name(args.glb.stem + "_peau.png")
    image.save(out, optimize=True)
    if args.apercu:
        gltf, blob = lire_glb(args.glb)
        tex = texture(gltf, blob).resize((args.taille, args.taille))
        dark = Image.blend(tex, Image.new("RGB", tex.size, (0, 0, 0)), 0.8)
        Image.composite(tex, dark, image).save(args.apercu)
    coverage = float(np.asarray(image).mean() / 255.0)
    if args.ecrire:
        ecrire(args.glb, out, hexa)
    print(json.dumps({"masque": str(out), "mesuree": hexa, "echantillons": count, "part": round(coverage, 3)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
