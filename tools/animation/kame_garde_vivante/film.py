"""Assemble les images du film muet d'un clip (Pillow) ; l'encodage est fait par preuves.sh.

python film.py <rendus/<clip>> <sortie_images> <clip> <légende_source>
Toile 1620×1140 : bandeau de légende, puis
  1) ×1, trois boucles : face | profil | trois quarts (corps entier, pieds visibles) et,
     dessous, le buste en trois quarts rapproché ;
  2) avant/après, mêmes caméras et lumière : en haut la garde actuelle (image 0 tenue,
     comme le jeu aujourd'hui), en bas la boucle ; ×1 puis ralenti ×0,5 identifié.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "kame_lance"))
from planche import police  # noqa: E402

VUES = ("face", "profil", "trois_quarts")
L, H, BANDEAU = 1620, 1140, 60


def _rang(dossier, f):
    return [Image.open(dossier / v / f"{f:04d}.png").convert("RGB").resize((540, 540)) for v in VUES]


def _toile(texte):
    im = Image.new("RGB", (L, H), (40, 38, 36))
    ImageDraw.Draw(im).text((16, 14), texte, fill=(240, 230, 210), font=police(28))
    return im


def _coller_rang(toile, imgs, y, legende=None):
    for i, im in enumerate(imgs):
        toile.paste(im, (i * 540, y))
    if legende:
        d = ImageDraw.Draw(toile)
        d.rectangle((0, y, 560, y + 40), fill=(40, 38, 36))
        d.text((10, y + 6), legende, fill=(255, 210, 120), font=police(24))


def principal(rendus, sortie, clip, source):
    sortie.mkdir(parents=True, exist_ok=True)
    n = len(list((rendus / "film" / "face").glob("*.png")))
    k = 0
    for boucle in range(3):
        for f in range(n):
            t = _toile(f"{clip} — vitesse ×1 — boucle {boucle + 1}/3 — t = {f / 60:.2f} s — {source}")
            _coller_rang(t, _rang(rendus / "film", f), BANDEAU)
            buste = Image.open(rendus / "buste" / f"{f:04d}.png").convert("RGB").resize((540, 540))
            t.paste(buste, (540, BANDEAU + 540))
            d = ImageDraw.Draw(t)
            d.text((40, BANDEAU + 560), "buste, trois quarts\nrapproché (même image)", fill=(240, 230, 210), font=police(24))
            t.save(sortie / f"{k:05d}.png")
            k += 1
    avant = _rang(rendus / "avant", 0)
    for ralenti in (1, 2):
        for f in range(n):
            for _ in range(ralenti):
                vit = "vitesse ×1" if ralenti == 1 else "RALENTI ×0,5"
                t = _toile(f"{clip} — avant / après — {vit} — t = {f / 60:.2f} s — mêmes caméras et lumière")
                _coller_rang(t, avant, BANDEAU, "AVANT : garde figée (image 0 tenue)")
                _coller_rang(t, _rang(rendus / "film", f), BANDEAU + 540, "APRÈS : garde vivante")
                t.save(sortie / f"{k:05d}.png")
                k += 1
    print("IMAGES", k)


if __name__ == "__main__":
    a = sys.argv[1:]
    principal(Path(a[0]), Path(a[1]), a[2], a[3])
