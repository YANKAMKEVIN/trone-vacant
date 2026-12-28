#!/usr/bin/env python3
"""Tenues : habille autrement un corps déjà animé, sans génération (variantes de `modeles.json`).

    python3 tools/assets/tenue.py --couleurs akissi     # les étoffes du corps : numéro, couleur, part
    python3 tools/assets/tenue.py [id…]                 # écrit assets/personnages/variantes/<id>.jpg
    python3 tools/assets/tenue.py --peau [id…]          # rend sa peau à une tenue déjà écrite, sans toucher aux étoffes

Les étoffes d'un corps sont ses groupes de couleurs hors de la peau et des cheveux (masque de la charte).
Chaque groupe reçoit une teinte (`data/personnages/tenues.json`) et garde ses plis, sa trame et ses ombres."""
import json
import os
import struct
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import peau_nue  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
DATA = os.path.join(ROOT, "data/personnages/tenues.json")
GROUPS = 6
LUMA = np.array([.2126, .7152, .0722])


def lab(rgb):
    """Espace opposé simple : clarté, rouge-vert, bleu-jaune (la clarté pèse moins que la teinte)."""
    light = rgb @ LUMA
    k = np.maximum(light, .06)[..., None]
    return np.concatenate([.55 * light[..., None], (rgb - light[..., None]) / k * .42], -1)


def load(base):
    folder = os.path.join(ROOT, "assets/personnages", base)
    rgb = np.asarray(Image.open(os.path.join(folder, f"{base}_0.jpg")).convert("RGB"), float) / 255
    mask = Image.open(os.path.join(folder, f"{base}_peau.png")).convert("RGB").resize(rgb.shape[1::-1], Image.BILINEAR)
    body = np.asarray(mask, float)[..., :2].max(-1) / 255
    return rgb, body


def head(base, shape, level=.825):
    """Zone de la texture portée par la tête (sommets au-dessus de `level` × la taille) : barbe et cheveux y restent."""
    raw = open(os.path.join(ROOT, "assets/personnages", base, base + ".glb"), "rb").read()
    size = struct.unpack("<I", raw[12:16])[0]
    doc, data = json.loads(raw[20:20 + size]), raw[28 + size:]
    def read(i):
        a = doc["accessors"][i]
        v = doc["bufferViews"][a["bufferView"]]
        kind, wide = {5123: np.uint16, 5125: np.uint32, 5126: np.float32}[a["componentType"]], {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]]
        start, step = v.get("byteOffset", 0) + a.get("byteOffset", 0), v.get("byteStride", 0) or np.dtype(kind).itemsize * wide
        return np.ndarray((a["count"], wide), kind, data, start, (step, np.dtype(kind).itemsize)).copy()
    out = Image.new("L", shape[1::-1], 0)
    draw = ImageDraw.Draw(out)
    for part in (p for m in doc["meshes"] for p in m["primitives"]):
        at, uv, ids = read(part["attributes"]["POSITION"]), read(part["attributes"]["TEXCOORD_0"]), read(part["indices"]).reshape(-1, 3)
        up = int(np.argmax(np.ptp(at, 0)))
        high = (at[:, up] - at[:, up].min()) / np.ptp(at[:, up])
        for tri in ids[(high[ids] > level).all(1)]:
            draw.polygon([(float(uv[k][0]) * shape[1], float(uv[k][1]) * shape[0]) for k in tri], fill=255)
    return np.asarray(out.filter(ImageFilter.MaxFilter(5)), float) / 255


def groups(rgb, body):
    """Centres des groupes d'étoffes, du plus grand au plus petit (toujours les mêmes)."""
    cloth = lab(rgb)[(body < .25) & (rgb.max(-1) > .05)]
    rng = np.random.default_rng(1)
    pts = cloth[rng.choice(len(cloth), min(30000, len(cloth)), replace=False)]
    centres = [pts[0]]
    for _ in range(GROUPS - 1):
        d = np.min([((pts - c) ** 2).sum(1) for c in centres], 0)
        centres.append(pts[np.argsort(d)[int(len(d) * .985)]])
    centres = np.array(centres)
    for _ in range(25):
        near = ((pts[:, None] - centres[None]) ** 2).sum(-1).argmin(1)
        centres = np.array([pts[near == k].mean(0) if (near == k).any() else centres[k] for k in range(GROUPS)])
    near = ((pts[:, None] - centres[None]) ** 2).sum(-1).argmin(1)
    share = np.bincount(near, minlength=GROUPS) / len(pts)
    order = np.argsort(-share)
    return centres[order], share[order]


def weights(rgb, centres):
    d = ((lab(rgb)[..., None, :] - centres) ** 2).sum(-1)
    w = np.exp(-(d - d.min(-1, keepdims=True)) / .004)
    return w / w.sum(-1, keepdims=True)


def dress(spec):
    rgb, body = load(spec["corps"])
    centres, _ = groups(rgb, body)
    w = weights(rgb, centres)
    light = rgb @ LUMA
    out = np.zeros_like(rgb)
    cloth = body < .25
    for k in range(GROUPS):
        tone = spec["etoffes"].get(str(k))
        if tone is None:
            out += w[..., k:k + 1] * rgb
            continue
        own = cloth & (w[..., k] > .6)
        middle = np.median(light[own]) if own.any() else .4
        target = np.array([int(tone[i:i + 2], 16) for i in (0, 2, 4)]) / 255
        ratio = np.clip(light / max(middle, .04), .25, 1.9)[..., None]
        # Les plis restent francs, sans brûler les clairs.
        painted = target * ratio ** .8
        painted = np.where(ratio > 1, target + (1 - target) * np.clip(ratio - 1, 0, 1) * .38, painted)
        out += w[..., k:k + 1] * painted
    keep = np.clip((body - .15) / .4, 0, 1)[..., None]
    if spec.get("tete") == "garder":
        keep = np.maximum(keep, head(spec["corps"], rgb.shape)[..., None])
    keep = np.maximum(keep, peau_nue.nue(spec["corps"], rgb, bord=32)[..., None])  # bras, cou, pieds oubliés par le masque
    out = out * (1 - keep) + rgb * keep
    return Image.fromarray((np.clip(out, 0, 1) * 255).round().astype("u1"))


def variant(name):
    return os.path.join(ROOT, "assets/personnages/variantes", name + ".jpg")


def bare(name, spec):
    """Rend la peau, les cheveux et les pieds d'origine (peau_nue.json) à la texture écrite de [name] ; la part changée."""
    done = np.asarray(Image.open(variant(name)).convert("RGB"), float) / 255
    base = Image.open(os.path.join(ROOT, "assets/personnages", spec["corps"], spec["corps"] + "_0.jpg")).convert("RGB")
    keep = Image.fromarray((peau_nue.nue(spec["corps"], np.asarray(base, float) / 255, bord=32) * 255).astype("u1"))
    size = done.shape[1::-1]
    rgb = np.asarray(base.resize(size, Image.LANCZOS), float) / 255
    keep = np.asarray(keep.resize(size, Image.BOX), float)[..., None] / 255
    share = ((np.abs(done - rgb).max(-1) > .1) & (keep[..., 0] > .5)).mean()
    out = done * (1 - keep) + rgb * keep
    return Image.fromarray((np.clip(out, 0, 1) * 255).round().astype("u1")), share


def main():
    if sys.argv[1:2] == ["--couleurs"]:
        for base in sys.argv[2:]:
            rgb, body = load(base)
            centres, share = groups(rgb, body)
            w = weights(rgb, centres)
            line = []
            for k in range(GROUPS):
                own = (body < .25) & (w[..., k] > .6)
                c = np.median(rgb[own], 0) if own.any() else np.zeros(3)
                line.append(f"{k}:{''.join(f'{int(v * 255):02x}' for v in c)} {share[k]:.0%}")
            print(base, " | ".join(line))
        return
    specs = json.load(open(DATA))["tenues"]
    if sys.argv[1:2] == ["--peau"]:
        for name in sys.argv[2:] or [n for n in specs if specs[n]["corps"] in peau_nue.reglages()]:
            image, share = bare(name, specs[name])
            if share > .0002:
                image.save(variant(name), quality=90, subsampling=0)  # chroma pleine : sinon l'étoffe bave sur la peau
            print(name, f"{share:.2%} de peau rendue")
        return
    for name in sys.argv[1:] or specs:
        path = variant(name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        image = dress(specs[name])
        image.thumbnail((1024, 1024), Image.LANCZOS)
        image.save(path, quality=88)
        print(name, os.path.getsize(path) // 1024, "Ko")


if __name__ == "__main__":
    main()
