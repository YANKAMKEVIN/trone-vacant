#!/usr/bin/env python3
"""Masque de peau d'un visage HD repeint (lot A14, docs/tech/visage.md).

`visage_hd.py` tire le masque du visage de celui du corps. Sur les modèles TRELLIS, ce masque
rate la peau du visage et prend la moitié du crâne pour des cheveux : le shader y pose alors le
relief des cheveux crépus, qui pique le front et le crâne de points clairs. Une fois le visage
repeint, la peau se lit directement dans sa texture : la couleur de référence est celle du
milieu du visage (joues et nez, au centre de la carte UV), et la peau est ce qui s'en approche
(écart ΔE en Lab, fondu doux). Le canal des cheveux (vert) reste vide : la repeinture porte déjà
les cheveux courts, foulards et barbes, que le relief du shader grisait d'un grain clair [D].

Peau sombre et peu saturée sous une coiffe claire (Sœur Ahou et les sept personnages de son
corps) : l'écart ΔE seul prenait le tissu gris ombré pour de la peau, et la correction de teinte
tachait la coiffe blanche de rose. Deux nombres en option posent alors un plancher de chroma
(nul en deçà du premier, plein au-delà du second) : le tissu, presque neutre, sort du masque [D].

Usage : masque_repeint.py assets/personnages/<id>/<id>_visage.jpg [chroma_nul chroma_plein]
        → réécrit <id>_visage_peau.png
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from masque_peau import srgb_vers_lab  # noqa: E402

TAILLE = (1024, 512)
# Zone de référence (part de la carte UV) : centre du visage, sous les yeux [D].
REF_U = (0.44, 0.56)
REF_V = (0.45, 0.60)
# Écarts ΔE pondérés : peau pleine en deçà, nulle au-delà [D]. Plus sombre que la référence, la
# clarté compte pleinement (texels noirs hors des îlots, tissus et cheveux sombres) ; plus clair,
# peu (reflets et joues éclairées restent de la peau, sans plaques pâles).
PLEIN, NUL = 18.0, 32.0
POIDS = np.array([1.0, 1.5, 1.5])
POIDS_CLAIR = 0.4


def _relie_au_centre(peau: np.ndarray, w: int, h: int) -> np.ndarray:
    """Garde la peau d'un seul tenant avec le milieu du visage : un foulard ou un tissu de même
    teinte, séparé du visage par la racine des cheveux, n'est pas recoloré en peau [D]."""
    binaire = Image.fromarray(((peau > 0.5) * 255).astype(np.uint8)).copy()
    for y in range(int(REF_V[0] * h), int(REF_V[1] * h), 4):
        for x in range(int(REF_U[0] * w), int(REF_U[1] * w), 4):
            if binaire.getpixel((x, y)) == 255:
                ImageDraw.floodfill(binaire, (x, y), 128, thresh=0)
    relie = Image.fromarray(((np.asarray(binaire) == 128) * 255).astype(np.uint8))
    return np.asarray(relie.filter(ImageFilter.MaxFilter(5)), dtype=np.float64) / 255.0


def masque(texture: Image.Image, chroma: tuple[float, float] | None = None) -> Image.Image:
    small = texture.convert("RGB").resize(TAILLE, Image.LANCZOS)
    lab = srgb_vers_lab(np.asarray(small, dtype=np.float64))
    w, h = TAILLE
    zone = lab[int(REF_V[0] * h):int(REF_V[1] * h), int(REF_U[0] * w):int(REF_U[1] * w)].reshape(-1, 3)
    ref = np.median(zone, axis=0)
    ecart = (lab - ref) * POIDS
    ecart[..., 0] = np.where(ecart[..., 0] > 0, ecart[..., 0] * POIDS_CLAIR, ecart[..., 0])
    delta = np.linalg.norm(ecart, axis=-1)
    peau = np.clip((NUL - delta) / (NUL - PLEIN), 0.0, 1.0)
    if chroma is not None:
        sature = np.hypot(lab[..., 1], lab[..., 2])
        peau *= np.clip((sature - chroma[0]) / max(chroma[1] - chroma[0], 1e-6), 0.0, 1.0)
    peau *= _relie_au_centre(peau, w, h)
    rgb = np.stack([peau, np.zeros_like(peau), np.zeros_like(peau)], -1)
    return Image.fromarray((rgb * 255).astype(np.uint8), "RGB")


def main() -> int:
    if len(sys.argv) not in (2, 4):
        print(__doc__)
        return 2
    tex = Path(sys.argv[1])
    out = tex.with_name(tex.stem + "_peau.png")
    chroma = (float(sys.argv[2]), float(sys.argv[3])) if len(sys.argv) == 4 else None
    image = masque(Image.open(tex), chroma)
    image.save(out, optimize=True)
    a = np.asarray(image, dtype=np.float64) / 255.0
    print(f"{out} : peau {a[..., 0].mean():.2f}, cheveux {a[..., 1].mean():.2f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
