#!/usr/bin/env python3
"""Fabrique les icônes de l'appli (3D et 2D) depuis le maître 1024 px.

Sortie dans assets/icone/ : icone_192.png (icône classique), icone_512.png (fiche Play Store,
écran titre), icone_avant_432.png et icone_fond_432.png (icône adaptative Android : le maître
réduit à 78 % avec bords fondus sur un dégradé bleu nuit tiré du maître, pour que le
masque du lanceur — rond, goutte, carré — ne coupe jamais la couronne).
Usage : python3 tools/assets/icone_android.py
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

RACINE = Path(__file__).resolve().parents[2]
MAITRE = RACINE / "docs/design/icone/icone_maitre_1024.png"
SORTIE = RACINE / "assets/icone"


def main() -> None:
    SORTIE.mkdir(parents=True, exist_ok=True)
    m = Image.open(MAITRE).convert("RGB")
    m.resize((192, 192), Image.LANCZOS).save(SORTIE / "icone_192.png", optimize=True)
    m.resize((512, 512), Image.LANCZOS).save(SORTIE / "icone_512.png", optimize=True)
    # fond adaptatif : dégradé rond, du bleu-vert du halo (centre) au bleu nuit des coins,
    # couleurs relevées sur le maître
    centre, bord = (2, 52, 80), (0, 14, 52)
    fond = Image.new("RGB", (432, 432), bord)
    halo = Image.radial_gradient("L").resize((432, 432), Image.BICUBIC)  # 0 au centre, 255 au bord
    fond = Image.composite(Image.new("RGB", (432, 432), bord), Image.new("RGB", (432, 432), centre), halo)
    fond.save(SORTIE / "icone_fond_432.png", optimize=True)
    # avant-plan : maître à 78 %, bords fondus (alpha) pour se raccorder au fond
    taille = round(432 * 0.78)
    petit = m.resize((taille, taille), Image.LANCZOS).convert("RGBA")
    masque = Image.new("L", (taille, taille), 0)
    marge = round(taille * 0.10)
    ImageDraw.Draw(masque).rectangle((marge, marge, taille - marge, taille - marge), fill=255)
    masque = masque.filter(ImageFilter.GaussianBlur(marge * 0.6))
    petit.putalpha(masque)
    avant = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    avant.paste(petit, ((432 - taille) // 2, (432 - taille) // 2), petit)
    avant.save(SORTIE / "icone_avant_432.png", optimize=True)


if __name__ == "__main__":
    main()
